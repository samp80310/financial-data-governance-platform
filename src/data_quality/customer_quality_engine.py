
import os
import re

import pandas as pd
import psycopg
from dotenv import load_dotenv

load_dotenv()

connection = psycopg.connect(
    host="localhost",
    port=os.getenv("POSTGRES_PORT", "5435"),
    dbname=os.getenv("POSTGRES_DB"),
    user=os.getenv("POSTGRES_USER"),
    password=os.getenv("POSTGRES_PASSWORD")
)

def check_customer_quality():
    try:
        with connection.cursor() as cursor:

            # Read customer data
            cursor.execute("""
                SELECT customer_id, first_name, last_name, email, phone
                FROM raw.customers
            """)

            rows = cursor.fetchall()
            columns = [description.name for description in cursor.description]
            df = pd.DataFrame(rows, columns=columns)

            # Convert empty strings and spaces into missing values
            df = df.replace(r"^\s*$", pd.NA, regex=True)

            total_records = len(df)

            # Retrieve active customer quality rules
            cursor.execute("""
                SELECT rule_id, rule_name, column_name,
                       quality_dimension, severity
                FROM governance.data_quality_rules
                WHERE asset_name = 'Customer Master'
                  AND is_active = TRUE
                ORDER BY rule_id
            """)

            rules = cursor.fetchall()

            print("\n====================================")
            print(" CUSTOMER DATA QUALITY ENGINE")
            print("====================================")

            for rule_id, rule_name, column_name, dimension, severity in rules:

                failed_records = 0
                failure_details = ""

                # Rule 1: Customer ID must not be missing
                if rule_name == "Customer ID Not Null":
                    failed_records = int(df["customer_id"].isna().sum())
                    failure_details = "Customer ID is missing or empty."

                # Rule 2: Customer email must be valid
                elif rule_name == "Customer Email Valid":
                    email_pattern = (
                        r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"
                    )

                    valid_email = df["email"].str.fullmatch(
                        email_pattern,
                        na=False
                    )

                    failed_records = int(
                        (df["email"].notna() & ~valid_email).sum()
                        + df["email"].isna().sum()
                    )

                    failure_details = (
                        "Customer email is missing or has an invalid format."
                    )

                # Rule 3: Customer phone must not be missing
                elif rule_name == "Customer Phone Not Null":
                    failed_records = int(df["phone"].isna().sum())
                    failure_details = "Customer phone is missing or empty."

                else:
                    print(f"Skipping unsupported rule: {rule_name}")
                    continue

                passed_records = total_records - failed_records

                status = "PASSED" if failed_records == 0 else "FAILED"

                # Save quality execution result
                cursor.execute("""
                    INSERT INTO governance.data_quality_results (
                        rule_id,
                        asset_name,
                        column_name,
                        quality_dimension,
                        total_records,
                        failed_records,
                        passed_records,
                        execution_status,
                        failure_details
                    )
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                """, (
                    rule_id,
                    "Customer Master",
                    column_name,
                    dimension,
                    total_records,
                    failed_records,
                    passed_records,
                    status,
                    failure_details if failed_records > 0 else None
                ))

                print(f"\nRule: {rule_name}")
                print(f"Severity: {severity}")
                print(f"Total records: {total_records}")
                print(f"Passed records: {passed_records}")
                print(f"Failed records: {failed_records}")
                print(f"Status: {status}")

            connection.commit()

            print("\n====================================")
            print(" QUALITY CHECKS COMPLETED")
            print("====================================")

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()


if __name__ == "__main__":
    check_customer_quality()

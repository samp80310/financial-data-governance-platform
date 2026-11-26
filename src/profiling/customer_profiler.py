
import os
from datetime import date, datetime

import pandas as pd
import psycopg
from dotenv import load_dotenv

load_dotenv()

# Database connection
connection = psycopg.connect(
    host="localhost",
    port=os.getenv("POSTGRES_PORT", "5435"),
    dbname=os.getenv("POSTGRES_DB"),
    user=os.getenv("POSTGRES_USER"),
    password=os.getenv("POSTGRES_PASSWORD")
)

# Registered asset ID for Customer Master
ASSET_ID = 1
TABLE_NAME = "customer_master"


def profile_table(df, asset_id, table_name, connection):
    """
    Profile every column in a data asset
    and store the results in PostgreSQL.
    """

    results = []

    for column in df.columns:

        series = df[column]
        non_null = series.dropna()

        total_records = len(df)
        null_count = int(series.isna().sum())
        distinct_count = int(series.nunique())
        duplicate_count = int(non_null.duplicated().sum())

        data_type = str(series.dtype)

        # Calculate min and max for numeric and date columns
        min_value = None
        max_value = None

        if not non_null.empty:

            first_value = non_null.iloc[0]

            if (
                pd.api.types.is_numeric_dtype(series)
                or isinstance(first_value, (date, datetime))
            ):
                min_value = str(non_null.min())
                max_value = str(non_null.max())

        results.append((
            asset_id,
            table_name,
            column,
            data_type,
            total_records,
            null_count,
            distinct_count,
            duplicate_count,
            min_value,
            max_value
        ))

    # Save profiling results
    with connection.cursor() as cursor:

        cursor.executemany(
            """
            INSERT INTO governance.data_profiling_results (
                asset_id,
                table_name,
                column_name,
                data_type,
                total_records,
                null_count,
                distinct_count,
                duplicate_count,
                min_value,
                max_value
            )
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """,
            results
        )

    connection.commit()

    print("\n--- COLUMN LEVEL PROFILING RESULTS ---")

    for result in results:
        print(
            f"Column: {result[2]} | "
            f"Total: {result[4]} | "
            f"Nulls: {result[5]} | "
            f"Distinct: {result[6]} | "
            f"Duplicates: {result[7]}"
        )

    print(f"\nSuccessfully saved {len(results)} profiling records.")


try:

    print("\n======================================")
    print(" FINANCIAL CUSTOMER DATA PROFILING")
    print("======================================")

    # Read actual Customer Master table
    df = pd.read_sql(
        "SELECT * FROM master_data.customer_master",
        connection
    )

    # Treat empty strings and whitespace as missing values
    df = df.replace(r"^\s*$", pd.NA, regex=True)

    print(f"\nTotal customer records: {len(df)}")

    # Existing customer quality checks
    print("\n--- Missing Values ---")
    print(df.isnull().sum())

    duplicate_ids = df["customer_id"].dropna().duplicated().sum()
    print(f"\nDuplicate customer IDs: {duplicate_ids}")

    # Duplicate customer details
    customer_columns = [
        "customer_name",
        "email",
        "phone_number",
        "date_of_birth",
        "country"
    ]

    duplicate_details = df.duplicated(
        subset=customer_columns,
        keep=False
    ).sum()

    print(
        f"Records involved in duplicate customer details: "
        f"{duplicate_details}"
    )

    # Invalid email validation
    email_pattern = (
        r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"
    )

    valid_email = df["email"].str.fullmatch(
        email_pattern,
        na=False
    )

    invalid_emails = (
        df["email"].notna() & ~valid_email
    ).sum()

    print(f"Invalid email addresses: {invalid_emails}")

    unique_ids = df["customer_id"].nunique()
    print(f"Unique customer IDs: {unique_ids}")

    # Run automated column-level profiling
    profile_table(
        df=df,
        asset_id=ASSET_ID,
        table_name=TABLE_NAME,
        connection=connection
    )

    print("\n======================================")
    print(" DATA PROFILING COMPLETED")
    print("======================================")

finally:
    connection.close()

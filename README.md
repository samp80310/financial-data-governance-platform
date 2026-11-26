# Financial Data Governance and Quality Management Platform
## Dashboard Preview

The Streamlit dashboard provides an overview of registered data assets, active data quality rules, quality pass rates, and failed validation checks.

![Financial Data Governance Dashboard](docs/images/data-quality-dashboard.png)


## Project Overview



This project demonstrates a practical financial-sector data governance and data quality management solution.



The platform is designed to manage banking data assets, profile customer master data, validate data quality, maintain historical profiling results and identify data quality deterioration over time.



This is an independently developed portfolio project using synthetic banking data.



## Technology Stack



\- Python 3.12

\- PostgreSQL 17

\- Docker and Docker Compose

\- Pandas

\- Psycopg

\- Streamlit

\- Plotly

\- SQL



## Architecture



The solution follows a simple data governance workflow:



1\. Customer source data is stored in CSV format.

2\. PostgreSQL stores banking data and governance metadata.

3\. Python performs data profiling and quality validation.

4\. SQL stores profiling history and identifies quality changes.

5\. Streamlit and Plotly provide governance monitoring and reporting.



## Implemented Features



\- Data Asset Register

\- Data Quality Rules Management

\- Customer Master Data Validation

\- Automated Column-Level Data Profiling

\- Historical Profiling Results

\- SQL-Based Data Quality Trend Detection

\- PostgreSQL Governance Metadata Storage

\- Streamlit Data Governance Dashboard



## Data Quality Monitoring Example



The profiling framework tracks missing values across multiple profiling executions.



Example:



| Profiling Run | Missing Phone Numbers |

|---|---:|

| Run 1 | 1 |

| Run 2 | 1 |

| Run 3 | 2 |



SQL window functions, including `LAG()`, are used to compare profiling executions and identify data quality deterioration.



## Project Structure



```text

financial-data-governance-platform/

├── data/

│   └── source/

├── sql/

├── src/

│   ├── data\_quality/

│   ├── profiling/

│   └── reporting/

├── tests/

├── docker-compose.yml

├── requirements.txt

└── README.md

```



## Project Setup



1\. Clone the repository.

2\. Create a Python virtual environment.

3\. Install dependencies using `pip install -r requirements.txt`.

4\. Create a local `.env` file with your PostgreSQL configuration.

5\. Start PostgreSQL using `docker compose up -d`.

6\. Execute the SQL scripts in the correct sequence.

7\. Run the profiling and data quality Python scripts.

8\. Launch the dashboard using Streamlit.



## Future Enhancements



\- Enterprise Metadata Management

\- Data Lineage and Impact Analysis

\- Master Data Management (MDM)

\- Reference Data Management

\- Source-to-Target Data Reconciliation

\- Pipeline Orchestration

\- Automated Governance Reporting



## Project Status



Active development. Additional governance and data management capabilities are being implemented incrementally.



\*\*Disclaimer:\*\* This is a personal learning and portfolio project using synthetic banking data. It is not a production banking system.


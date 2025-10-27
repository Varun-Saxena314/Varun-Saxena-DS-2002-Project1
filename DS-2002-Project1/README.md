# DS-2002 Project 1 – Sakila ETL Data Processor


Varun Saxena 

---

## Overview

This project demonstrates an end-to-end ETL (Extract, Transform, Load) data pipeline that integrates data from multiple systems into a dimensional data mart for analysis. It combines structured, semi-structured, and unstructured data sources to model a star schema suitable for OLAP-style queries.

To fulfill the requirements, I used:

- MySQL (Sakila database) – Structured relational data (OLTP)
- MongoDB Atlas – NoSQL data for film streaming information
- Local CSV file – Semi-structured regional data
- Python and Jupyter Notebook – For data extraction, transformation, and loading

---

## Data Mart

The data I used was from Sakila, and I made a data mart that replicated the business process of film rentals and streaming.

---

## ETL Pipeline

I took rental, film, category, and payment data from MySQL, pulled streaming data from MongoDB, and pulled regional data from my file source csv. I created a dim_date table, and joined with Sakila, MongoDB, and the CSV file to make my new tables - dim_film, dim_date, dim_customer, dim_store, and fact_rental. I then loaded all tables into sakila_dw.

---

## Analytical Queries

Four SQL queries are used to demonstrate data mart functionality:

1. Rentals per month and category
2. Revenue by region and quarter
3. Average rental duration by film rating and category
4. Streaming platform performance (data merged from MongoDB)

Each query performs aggregations using joins across at least three tables.

---

## Files

- `DS-2002-Project1.ipynb` – Main Jupyter Notebook containing all ETL and query code
- `data/film_streaming_data.json` – MongoDB streaming data
- `data/regions.csv` – Regional mapping data
- `data/dim_date_creation.sql` – SQL script used to generate and populate the `dim_date` table
- `data/sakila-schema.sql` and `data/sakila-data.sql` – Provided Sakila database schema and data files

---

## Cloud and Local Configuration

- **MySQL Host:** Local instance at `127.0.0.1`
- **MongoDB Atlas Cluster:** `varunsakilacluster.536ynql.mongodb.net`
- **Database:** `sakila_dw` (Data Warehouse)
- **Source Database:** `sakila` (Operational Data)

---

## Reproducibility

To replicate the project:

1. Import the `sakila` schema and data into MySQL.
2. Run the `dim_date_creation.sql` script in MySQL Workbench to build the date dimension.
3. Execute the Jupyter Notebook (`DS-2002-Project1.ipynb`) from top to bottom.
4. Ensure you have an active MongoDB Atlas connection for the streaming dataset.

# Lakehouse Platform (Multi-Source Data Integration)

A lakehouse-style data integration platform that ingests data from external sources, processes it through a Bronze → Silver → Gold architecture using Apache Spark, and publishes analytics-ready outputs to PostgreSQL.

## Why This Project Is Useful

This project mirrors real-world data engineering systems:

- Raw → cleaned → aggregated data layers
- Schema-safe processing with Parquet
- Batch analytics with Spark
- Curated outputs served from PostgreSQL
- Fully reproducible local environment using Docker

It is designed to be:
- Interview-ready
- Extendable to new data sources
- Easy to debug and reason about

## Architecture Overview

External API  
→ Bronze (raw JSON)  
→ Silver (cleaned Parquet)  
→ Gold (aggregated Parquet)  
→ PostgreSQL (analytics)

## Tech Stack

- Python
- FastAPI
- Apache Spark (PySpark)
- PostgreSQL
- Docker & Docker Compose
- PowerShell (Windows automation)

## Services

- postgres: analytics warehouse
- ingestion-api: API-driven ingestion to Bronze
- spark: batch processing Bronze → Silver → Gold

## Folder Layout

lakehouse-platform/
├── data/
│   ├── bronze/
│   ├── silver/
│   └── gold/
├── ingestion-api/
├── spark/
│   ├── jobs/
│   └── utils/
├── warehouse/
│   └── init.sql
├── run.ps1
├── inspect.ps1
├── stop.ps1
└── docker-compose.yml

## Environment Configuration

Create a .env file in the project root:

APP_ENV=local

POSTGRES_USER=lakehouse  
POSTGRES_PASSWORD=lakehouse  
POSTGRES_DB=analytics  
POSTGRES_PORT=5432  

API_PORT=8000  
DATA_ROOT=/data  

JDBC_URL=jdbc:postgresql://postgres:5432/analytics

## How to Run the Full Pipeline

Run everything end-to-end:

powershell
./run.ps1

This will:
- Build and start all Docker services
- Ingest data from the external API
- Run Bronze → Silver → Gold Spark jobs
- Publish Gold metrics to PostgreSQL

## Manual Inspection

To manually inspect data and reproduce validation steps:

powershell
./inspect.ps1

This opens:
- PostgreSQL (psql)
- PySpark for Silver inspection
- PySpark for Gold inspection

## Stop the Platform

To stop all services:

powershell
./stop.ps1

## Gold Output

PostgreSQL table: analytics.user_post_metrics

Columns:
- user_id
- post_count
- computed_at

This table is written by Spark via JDBC and is immediately queryable.

## Key Design Decisions

- Parquet for Silver and Gold layers
- Spark for scalable batch processing
- PostgreSQL as analytics serving layer
- PowerShell for reproducible local execution

## Summary

This project demonstrates an end-to-end lakehouse pipeline:
- Ingestion
- Transformation
- Aggregation
- Analytics publishing

It provides a strong, extensible foundation for future data platform enhancements.

# Business Data Ontology: Domains and Analytical Facts

## 1. Overview

A **Business Data Ontology** defines the key business concepts, their relationships, and how business activities are represented across an organisation's data ecosystem.

Within the E-Commerce Revenue Intelligence Platform, the ontology provides a business-oriented view of the relationships between customers, orders, products, marketing campaigns, website sessions, and customer interactions.

It establishes a common understanding of business entities and supports consistent analytical modelling, metric definitions, reporting, and AI-driven analytics.

## 2. Business Data Domains

The ontology is organised into five core business domains.

| Business Domain | Core Business Concepts | Analytical Facts and Metrics |
|---|---|---|
| Commerce & Orders | Customer, Order, Order Item, Product | Orders, units sold, gross revenue, refunds, net revenue, average order value (AOV) |
| Customer | Customer, Customer Segment, Customer Journey | New customers, returning customers, repeat purchase rate, customer lifetime value (CLV) |
| Product | Product, Category, Brand | Product revenue, units sold, gross profit, gross margin |
| Marketing & Campaigns | Campaign, Channel, Marketing Spend, Attribution | Marketing spend, impressions, clicks, CTR, CPC, ROAS, attributed revenue |
| Website & Behaviour | Session, Event, Page, Device | Sessions, page views, product views, add-to-cart events, checkout events, purchases, conversion rate |

## 3. Core Business Relationships

The ontology describes how business entities interact.

| Business Entity | Relationship | Related Entity |
|---|---|---|
| Customer | Places | Order |
| Order | Contains | Order Item |
| Order Item | References | Product |
| Customer | Generates | Session |
| Session | Contains | Event |
| Campaign | Attracts | Session |
| Order | Generates | Revenue |
| Campaign | Influences | Order through attribution analysis |

### Example Business Relationship Flow

```text
CUSTOMER
   |
   | places
   v
ORDER
   |
   | contains
   v
ORDER ITEM
   |
   | references
   v
PRODUCT


CAMPAIGN
   |
   | attracts
   v
SESSION
   |
   | contains
   v
EVENT
```

Campaign influence on orders is evaluated through an attribution model. It should not be interpreted as a direct relationship without supporting attribution data.

## 4. Ontology-to-Analytics Mapping

The business concepts are mapped to analytical models in the dbt data warehouse.

| Business Concept | Analytical Model | Grain |
|---|---|---|
| Orders | `fact_orders` | One row per order |
| Order Items | `fact_order_items` | One row per order item |
| Customer | `fact_customer_lifetime_value` | One row per customer |
| Product | `fact_product_performance` | One row per product |
| Campaign | `fact_campaign_performance` | One row per campaign and date |
| Customer Behaviour | `fact_customer_events` | One row per customer event |
| Revenue Attribution | `fact_revenue_attribution` | Attribution results at the defined attribution grain |

## 5. Analytical Facts and Business Metrics

The ontology provides the business context for interpreting analytical facts.

### Commerce & Revenue
- Total orders
- Gross revenue
- Refunds
- Net revenue
- Average order value (AOV)

### Customer Analytics
- New and returning customers
- Repeat purchase rate
- Customer lifetime value
- Customer purchase behaviour

### Product Performance
- Units sold
- Product revenue
- Gross profit
- Gross margin

### Marketing Performance
- Marketing spend
- Impressions and clicks
- Click-through rate (CTR)
- Cost per click (CPC)
- Return on ad spend (ROAS)
- First-touch, last-touch, linear and position-based attribution

### Website Behaviour
- Sessions
- Page views
- Product views
- Add-to-cart events
- Checkout events
- Purchases
- Purchase conversion rate

## 6. Role in the Data Architecture

The Business Data Ontology provides a conceptual foundation for the analytical architecture.

```text
Business Data Sources
        |
        v
Google BigQuery
        |
        v
dbt Transformation Layer
(Staging → Intermediate → Marts)
        |
        v
Business Data Ontology
(Domains, Entities and Relationships)
        |
        v
Semantic / Metric Layer
(Governed Business Definitions)
        |
        v
Analytics & Consumption
(Streamlit Dashboards / Gemini AI Analyst)
```

The ontology, dimensional models, and semantic layer have distinct responsibilities:

- **Ontology:** Defines business concepts and relationships.
- **Dimensional modelling:** Organises facts and dimensions for analytical queries.
- **Semantic layer:** Provides consistent, governed definitions of business metrics.
- **Analytics layer:** Enables dashboards, reporting, and AI-assisted business analysis.

## 7. Business Value

The ontology supports:

- A shared understanding of business terminology across technical and business teams.
- Consistent interpretation of revenue, customer, product, and marketing data.
- Better alignment between business requirements and data warehouse models.
- Clearer relationships between business entities and analytical facts.
- A foundation for governed self-service analytics and AI-powered insights.

## 8. Implementation Status

This ontology represents the conceptual business model for the E-Commerce Revenue Intelligence Platform.

Its relationships and domain definitions provide a foundation for the existing dbt analytical models. A fully implemented ontology or dedicated ontology engine is a separate implementation step and should not be assumed to exist solely because these concepts are documented.

---

**Project:** E-Commerce Revenue Intelligence Platform  
**Core Technologies:** Google BigQuery, dbt, Python, Streamlit, Gemini  
**Documentation:** Business Data Ontology – Domains, Relationships and Analytical Facts
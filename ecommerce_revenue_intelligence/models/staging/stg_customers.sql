select customer_id ,
safe_cast(first_order_date as date ) as first_order_date,
trim(city) as city,
upper(trim(country)) as country,
lower(trim(customer_segment)) as customer_segment,
LOWER(TRIM(acquisition_channel)) AS acquisition_channel
from
 {{ source('raw_ecommerce', 'customers') }}

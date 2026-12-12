SELECT
    TRIM(refund_id) AS refund_id,
    TRIM(order_id) AS order_id,
    SAFE_CAST(refund_date AS DATE) AS refund_date,
    refund_amount,
    TRIM(refund_reason) AS refund_reason

FROM {{ source('raw_ecommerce', 'refunds') }}
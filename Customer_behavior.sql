Select * from customer limit 20

-- Q1. Qual é a receita total gerada por clientes do sexo masculino e feminino?
select gender, SUM(purchase_amount) as revenue
from customer
group by gender

-- Q2. Quais clientes utilizaram desconto, mas ainda assim gastaram acima do valor médio de compra?
select customer_id, purchase_amount
from customer
where discount_applied = 'Yes' and purchase_amount >= (select AVG(purchase_amount) from customer)

-- Q3. Quais são os 5 produtos com a maior média de avaliações?
select item_purchased, ROUND(AVG(review_rating::numeric),2) as "Average Product Rating"
from customer
group by item_purchased
order by avg(review_rating) desc
limit 5;
-- Q4. Compare o valor médio das compras entre o frete padrão e o frete expresso.
select shipping_type,
avg(purchase_amount)
from customer
where shipping_type in ('Standard','Express')
group by shipping_type
-- Q5. Os clientes assinantes gastam mais? Compare o gasto médio e a receita total entre assinantes e não assinantes.
select subscription_status,
count(customer_id) as total_customers,
round(AVG(purchase_amount),2) as avg_spend, 
round(SUM(purchase_amount),2) as total_revenue
from customer
group by subscription_status
order by total_revenue, avg_spend desc;
-- Q6. Quais são os 5 produtos com a maior porcentagem de compras realizadas com desconto?
select item_purchased,
ROUND(100 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 else 0 END)/COUNT(*),2) as discount_rate
from customer
group by item_purchased
order by discount_rate desc
limit 5;
-- Q7. Classifique os clientes em Novos, Recorrentes e Fiéis, com base no número total de compras anteriores, e mostre a quantidade de clientes em cada segmento.
with customer_type as( 
select customer_id, previous_purchases,
case
	when previous_purchases = 1 THEN 'New'
	when previous_purchases BETWEEN 2 and 10 then 'Returning'
	else 'loyal'
	end as customer_segment	
from customer
)

select customer_segment, count(*) as "Number of Customers"
from customer_type
group by customer_segment
-- Q8. Quais são os 3 produtos mais comprados em cada categoria?
with item_counts as (
select category,
item_purchased,
COUNT(customer_id) as total_orders,
row_number() over (partition by category order by count(customer_id) desc) as item_rank
from customer
group by category, item_purchased
)

select item_rank, category, item_purchased, total_orders
from item_counts
where item_rank <= 3;

-- Q9. Os clientes recorrentes (com mais de 5 compras anteriores) também têm maior probabilidade de se tornarem assinantes?
select subscription_status,
count(customer_id) as repeat_buyers
from customer
where previous_purchases > 5
group by subscription_status

-- Q10. Qual é a contribuição de cada faixa etária para a receita total?
select age_group,
SUM(purchase_amount) as total_revenue
from customer
group by age_group
order by total_revenue desc;

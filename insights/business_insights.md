# Business Insights and Recommendations

Delivered orders, 2023–2025, INR. The data is synthetic.

## Key findings
1. **Steady growth.** Revenue rose from ₹466M (2023) to ₹551M (2024, +18%) and ₹623M (2025, +13%). Profit margin stayed flat at about 21.4%, so growth is not coming from better margins.
2. **Heavy reliance on Electronics.** Electronics brings ₹1,269M (77% of revenue) at only a 17% margin. Higher-margin categories (Beauty 52%, Fashion 45%, Books 45%) are small.
3. **Seasonality.** October and November made up 23.5% of 2025 revenue (₹73M per month against about ₹34–45M in the first half of the year).
4. **Regional concentration.** South is 40% of revenue (₹655M), then North (₹379M), West (₹370M) and East (₹236M). The top stores are Mumbai (08), Bengaluru (04) and Hyderabad (01).
5. **Channels.** In-store drives ₹1,016M and online ₹624M (38%).
6. **Discounts do not lift volume.** Units per order line stay near 1.40 at every discount level from 0% to 25%.
7. **Delivery performance.** 14.2% of shipments arrive late. India Post is worst (34.2% late), then DTDC (19.3%); BlueDart is best (7.1%).
8. **Order leakage.** 5.0% of orders are returned and 4.1% are cancelled.
9. **Customers.** Retention is very high (98.4% of 2024 buyers purchased again in 2025), a property of the synthetic data. 1,095 customers (₹351M lifetime value) have been inactive for 90 days or more, 382 of them for more than 180 days.
10. **Inventory.** 779 store-product rows (12.8%) are at or below their reorder level and 149 (2.5%) are out of stock.

## Predictions (Jan–Mar 2026)
- Linear trend: about ₹61M, ₹62M and ₹63M per month. It ignores seasonality and is likely too high.
- Seasonal forecast (2025 month × growth rate): about ₹44M, ₹37M and ₹45M. This better matches the early-year dip and is the one to plan with.

## Recommendations
| # | Action | Evidence |
|---|---|---|
| 1 | Push higher-margin categories through bundles with Electronics purchases | Electronics is 77% of revenue at a 17% margin |
| 2 | Plan inventory and marketing for September to November; run offers in January and February | Oct–Nov is 23.5% of annual revenue |
| 3 | Cap discounts and test targeted offers instead | No increase in units at higher discounts |
| 4 | Review India Post and DTDC contracts or shift volume to BlueDart and Delhivery | 34% and 19% late against 7% and 11% |
| 5 | Use `sp_restock_alert` weekly and reorder the 149 out-of-stock items first | Stock-outs lose sales |
| 6 | Run win-back campaigns for the 382 high-risk customers | ₹113M of lifetime value at risk |
| 7 | Grow East and West and the smaller stores (Patna, Kolkata 18, Kochi) | East is 14% of revenue |
| 8 | Investigate returns and cancellations (9.1% of orders) | Lost revenue and handling cost |

## Limitations
Synthetic data; no marketing spend, shipping cost or supplier lead times, so profit is product margin only. Inventory is a snapshot, so inventory turnover uses current stock value.

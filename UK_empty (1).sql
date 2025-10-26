
select * from [dbo].[railway]
-----------------------------------🚄 1. التحليل العام للرحلات | General Trip Analysis

-- 1.1 إجمالي عدد المعاملات - Total Transactions
 select count(*) as [Total Transactions]from [dbo].[railway]

-- 1.2 إجمالي الإيرادات - Total Revenue
 select sum(cast(price as float)) as [Total Revenue] from [dbo].[railway]

-- 1.3 أكثر محطات المغادرة تكرارًا - Top Departure Stations
select departure_Station,count(*) as[Trips] from  [dbo].[railway] 
group by departure_Station
order by [Trips]  desc
-- 1.4 أكثر محطات الوصول تكرارًا - Top Arrival Destinations
select [Arrival_Destination] ,count(*) as[Trips] from  [dbo].[railway] 
group by  [Arrival_Destination]
order by [Trips]  desc

-------------------------------------⏱️ 2. التحليل الزمني والتأخيرات | Timing & Delay Analysis

-- 2.1 عدد الرحلات المتأخرة - Delayed Trips Count
Select count(*) as [Total Dalayed trips]from  [dbo].[railway]
where Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time

-- 2.2 متوسط مدة التأخير بالدقائق - Average Delay (Minutes)
select avg(DATEDIFF(MINUTE,arrival_time,Actual_Arrival_Time)) as[Average Delay (Minutes)]
from [dbo].[railway]
where Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time

-- 2.3 أسباب التأخير - Reasons for Delay
 select reason_for_delay,count(*)as [delay Count] from [dbo].[railway]
 where Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time
 group by reason_for_delay
 order by [delay Count] desc

-- 2.4 أكثر 5 محطات مغادرة تسبب تأخير - Top 5 Delaying Departure Stations
select   top 6 departure_Station,count(*) as[Trips] from  [dbo].[railway] 
where Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time
group by departure_Station
order by [Trips]  desc

-- 2.5 معدل الرحلات المتأخرة (%) - Delay Rate (%)
 select
 round(100*count( case when Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time then 1  end)/count(*),2)

 from [dbo].[railway]

-- 2.6 أكثر المسارات تأخيرًا - Most Delayed Routes
 select[Departure_Station],[Arrival_Destination],[Total_trips], [Delay_trips],[Delay %]
 from
 (
	 select [Departure_Station],[Arrival_Destination],count(*)as [Total_trips],
	 count( case when Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time then 1  end) as [Delay_trips],
	 round(100*count( case when Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time then 1  end),2)/count(*)  as [Delay %]
	 from [dbo].[railway]
	group by [Departure_Station],[Arrival_Destination]

)as delay_table where [Delay_trips]<>0
order by [Delay_trips] desc

--------------------------------------💳 3. تحليل الدفع والاسترداد | Payment & Refund Analysis

-- 3.1 تحليل طرق الدفع - Payment Method Analysis
 select [Payment_Method],count(*) as [Transactions],
 sum(cast(price as float))as [Revenue],
 sum(case when refund_request='yes' then cast(price as float) end) as [Refund],
 sum(case when refund_request='No' then cast(price as float) end) as [Actual]
 from [dbo].[railway]
 group by [Payment_Method]
 order by [Revenue]
------------------------------------------------------------------
 select [Payment_Method],[Transactions],[Revenue],[Refund],[Revenue]-[Refund] as [Actual]
 from 
 (
 select [Payment_Method],count(*) as [Transactions],
 sum(cast(price as float))as [Revenue],
 sum(case when refund_request='yes' then cast(price as float) end) as [Refund]
 from [dbo].[railway]
 group by [Payment_Method]

 )as [payment_method_table]
  order by [Revenue]
-- 3.2 عدد طلبات الاسترداد - Refund Request Count
 
 select [Refund_Request],count(*)as [Refund Request Count] from [dbo].[railway] 
 group by [Refund_Request]
-- 3.3 معدل طلبات الاسترداد (%) - Refund Rate (%)
 select
  round(100*count(case when refund_request='yes' then 1 end)/count(*),2)as [Refund Rate (%)]
  from [dbo].[railway]

------------------------------------🎟️ 4. تحليل التذاكر والبطاقات | Ticket & Railcard Analysis

-- 4.1 استخدام Railcards - Railcard Usage
 select [Railcard],count(*) [Usage count],sum(cast(price as float))as [Total Paid]
 from [dbo].[railway]
 where refund_request='No'
 group by [Railcard]
 order by [Usage count]

-- 4.2 تحليل الريلكارد من حيث عدد التأخيرات - Railcard Delay Analysis
    select [Railcard],count(*) [Usage count],sum(cast(price as float))as [Total Paid]
	from [dbo].[railway]
 where refund_request='No'
 group by [Railcard]
 order by [Usage count]

  select [Railcard],count(*) [Usage count],sum(cast(price as float))as [Total Paid],
  count( case when Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time then 1  end) as [Delay_trips]
 from [dbo].[railway]
 where refund_request='No'and Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time
 group by [Railcard]
 order by [Usage count]

-- 4.3 الإيرادات حسب فئة التذكرة - Revenue by Ticket Class
 select [Ticket_Class],count(*) as [Total Trips],
 sum(cast(price as float)) as [Revenue]
 from [dbo].[railway]
 where refund_request='No'
 group by [Ticket_Class]
 order by [Revenue]

-- 4.4 عدد الرحلات حسب نوع التذكرة - Trips by Ticket Type
  select [Ticket_Type] ,count(*) as [Total Trips],
 sum(cast(price as float)) as [Revenue]
 from [dbo].[railway]
 where refund_request='No'
 group by  [Ticket_Type]
 order by [Revenue]

-- 4.5 تحليل التأخير حسب نوع التذكرة - Delay by Ticket Type
   select [Ticket_Type] ,count(*) as [Total Trips],
 sum(cast(price as float)) as [Revenue]
 from [dbo].[railway]
 where refund_request='No'and Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time 
 group by  [Ticket_Type]
 order by [Revenue]



-------------------------------📊 5. مؤشرات عامة (لوحة معلومات) | General KPIs Summary (Dashboard)

-- 5.1 نظرة شاملة - Overview KPIs
 



-------------------------------------📅 6. التحليل الزمني المتقدم | Advanced Date/Time Analysis

-- 6.1 الرحلات حسب أيام الأسبوع - Trips by Day of Week
 select datename(weekday,date_of_journey) as [Day],count(*)as [Total Trips] from [dbo].[railway]
 group by datename(weekday,date_of_journey)
 order by [Total Trips] desc

    select datename(weekday,date_of_journey) as [Day],count(*)as [Total Trips] from [dbo].[railway]
  where Journey_Status ='Cancelled'
   group by datename(weekday,date_of_journey)
 order by [Total Trips] desc

  select datename(weekday,date_of_journey) as [Day],count(*)as [Total Trips] from [dbo].[railway]
  where Journey_Status <>'Cancelled'
   group by datename(weekday,date_of_journey)
 order by [Total Trips]


-- 6.2 ساعات الذروة في الشراء - Peak Purchase Hours
 select datepart(hour,[Time_of_Purchase]) as [Hour],count(*) as [Total Trips] from [dbo].[railway]
 group by datepart(hour,[Time_of_Purchase]) 
 order by [Total Trips]

-- 6.3 تحليل موسمي (شهري) - Monthly Seasonality
 
 select month([Date_of_Journey]) ,count(*) as [Total Trips] from [dbo].[railway]
  group by month([Date_of_Journey]) 
 order by [Total Trips]

  select datepart(month,[Date_of_Journey]) ,count(*) as [Total Trips] from [dbo].[railway]
  where Journey_Status <>'Cancelled'
  group by datepart(month,[Date_of_Journey])  
 order by [Total Trips]

 select format([Date_of_Journey],'MMMM') as [Month] ,count(*) as [Total Trips] from [dbo].[railway]
  where Journey_Status <>'Cancelled'
  group by format([Date_of_Journey],'MMMM') 
 order by [Total Trips]
-- 6.4 تحليل سنوي - Yearly Analysis


 select year([Date_of_Journey]) as [Year] ,count(*) as [Total Trips] from [dbo].[railway]
  where Journey_Status <> 'Cancelled'
  group by year([Date_of_Journey]) 
 order by [Total Trips]


-- 6.5 ترند عدد الرحلات شهرياً - Monthly Trip Trend
  select format([Date_of_Journey],'yyyy-MMM') as [Month] ,count(*) as [Total Trips] from [dbo].[railway]
  where Journey_Status <>'Cancelled'
  group by format([Date_of_Journey],'yyyy-MMM') 
 order by [Total Trips]

-- 6.6 أكثر أيام ازدحاماً - Busiest Travel Days (Top 5)
 select top 5 [Date_of_Journey],count(*) as [Total Trips] from [dbo].[railway]
 group by [Date_of_Journey]
 order by [Total Trips] desc

-- 6.7 الإيرادات حسب الشهر والفئة - Revenue by Month & Class
 select format([Date_of_Purchase],'yyyy-MMM'),[Ticket_Class],sum(cast(price as float)) as [Revenue]
 from [dbo].[railway]
  where refund_request='No'
 group by format([Date_of_Purchase],'yyyy-MMM'),[Ticket_Class]
 order by format([Date_of_Purchase],'yyyy-MMM')


-- 6.8 تحليل يوم شراء التذكرة - Ticket Purchase Day Analysis
  select format([Date_of_Purchase],'dddd'),[Ticket_Class],sum(cast(price as float)) as [Revenue]
 from [dbo].[railway]
  where refund_request='No'
 group by format([Date_of_Purchase],'dddd'),[Ticket_Class]
 order by format([Date_of_Purchase],'dddd')

-----------------------------------------------⏳ 7. تحليل وقت الحجز والتأخير | Booking Lead Time & Delay

-- 7.1 فرق الوقت بين الحجز والرحلة - Booking Lead Time
 select datediff(day,[Date_of_Purchase],[Date_of_Journey]) as [Day In Advance],
 count(*) as [Booking request]
 from [dbo].[railway]
 group by datediff(day,[Date_of_Purchase],[Date_of_Journey])
 order by datediff(day,[Date_of_Purchase],[Date_of_Journey]) desc

-- 7.2 تحليل وقت الحجز مقابل التأخير - Booking Time vs Delay

  select datediff(day,[Date_of_Purchase],[Date_of_Journey]) as [Day In Advance],
 count(*) as [Booking request],
 count(case when Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time then 1 end) as [Delayed Trips]
 from [dbo].[railway]
 group by datediff(day,[Date_of_Purchase],[Date_of_Journey])
 order by datediff(day,[Date_of_Purchase],[Date_of_Journey]) desc

-- 7.3 تحليل حسب فرق الوقت بين الحجز والرحلة - Booking Lead Time
 



----------------------------------🌅 8. تحليلات متقدمة إضافية | Extra Advanced Insights

-- 8.1 التأخير حسب وقت المغادرة - Delay by Departure Time
 select datepart(hour,[Departure_Time]) as [Departure hour] ,count(*) as [Total trips] ,
  count(case when Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time then 1 end) as [Delayed Trips]
 
 from [dbo].[railway]
 group by datepart(hour,[Departure_Time])
 order by [Delayed Trips] desc

-- 8.2 مقارنة الفترات الزمنية للرحلات - Morning vs Evening Trips
 select 
 case 
  when datepart(hour,[Departure_Time]) between 6 and 11 then 'Morning'
  when datepart(hour,[Departure_Time]) between 12 and 17 then 'Afternoon'
  when datepart(hour,[Departure_Time]) between 18 and 23 then 'Evening'
  else 'Night'
end as Time_slot,
count(*) as [Total Trips],
count(case when Journey_Status='Delayed' and Actual_Arrival_Time<>Arrival_Time then 1 end) as [Delayed Trips]
from [dbo].[railway]
group by 
  
 case 
  when datepart(hour,[Departure_Time]) between 6 and 11 then 'Morning'
  when datepart(hour,[Departure_Time]) between 12 and 17 then 'Afternoon'
  when datepart(hour,[Departure_Time]) between 18 and 23 then 'Evening'
  else 'Night'
end

-- 8.3 مقارنة طرق الدفع من حيث متوسط السعر - Payment Method Avg Price
 select [Payment_Method],
 count(*) as [total Trips],
 round(avg(cast(price as float)),2) as [AVG Price],
 sum(cast(price as float)) as [Total Revenue]

 from [dbo].[railway]
 group by [Payment_Method]

-- 8.4 متوسط الإيرادات لآخر 3 شهور - Avg Revenue Last 3 Months
 select round(avg([Monthly revenue]),2) as [AVG Monthly revenue]
 from 
 (
	 select top 3 format([Date_of_Purchase],'yyyy-MM') as [Month],
	 sum(cast(price as float))as [Monthly revenue]
	 from [dbo].[railway]
	 group by format([Date_of_Purchase],'yyyy-MM')
	 order by [Month] desc
)as last_3_months
 
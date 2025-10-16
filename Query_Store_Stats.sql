WITH stats_hourly AS(
SELECT 
	 rts.plan_id
	,dateadd(hour, datediff(hour, 0, rti.start_time), 0)							AS	Interval_Date
	,Sum(rts.count_executions)														AS	total_count_executions
	,Round(Sum(rts.count_executions * rts.avg_cpu_time), 2)							AS	total_cpu_time
	,Round(Sum(rts.count_executions * rts.avg_duration), 2)							AS	total_duration
	,Round(Sum(rts.count_executions * rts.avg_logical_io_reads), 2)					AS	total_logical_io_reads
	,Round(Sum(rts.count_executions * rts.avg_physical_io_reads), 2)				AS	total_physical_io_reads
	,Round(Sum(rts.count_executions * rts.avg_rowcount), 2)							AS	total_rowcount
FROM sys.query_store_runtime_stats												rts
JOIN sys.query_store_runtime_stats_interval										rti	ON	rti.runtime_stats_interval_id		= rts.runtime_stats_interval_id
WHERE	1=1
--	AND CAST(rti.start_time AS DATE)				BETWEEN '2024-01-01'	AND '2024-03-19'
GROUP BY
	rts.plan_id
	,dateadd(hour, datediff(hour, 0, rti.start_time), 0)	
)

SELECT
	 obj.name																		AS	Related_Object
	,CAST(rts.Interval_Date AS DATE)												AS	Stat_Date
	,rts.Interval_Date																AS	Interval_Start		-->	1*
	,qsp.query_id
	,rts.plan_id
	,SUM(rts.total_count_executions)												AS	total_count_executions
	,Round(SUM(rts.total_cpu_time)/1000000, 2)										AS	total_cpu_time
	,Round(SUM(rts.total_duration)/1000000, 2)										AS	total_duration
	,Round(SUM(rts.total_cpu_time)/3600000000, 2)									AS	total_cpu_time_hours
	,Round(SUM(rts.total_duration)/3600000000, 2)									AS	total_duration_hours
	,Round(SUM(rts.total_logical_io_reads), 2)										AS	total_logical_io_reads
	,Round(SUM(rts.total_physical_io_reads), 2)										AS	total_physical_io_reads
	,Round(SUM(rts.total_rowcount), 2)												AS	total_rowcount
	,Round(SUM(rts.total_cpu_time)/1000/SUM(rts.total_count_executions), 2)			AS	avg_cpu_time
	,Round(SUM(rts.total_duration)/1000/SUM(rts.total_count_executions), 2)			AS	avg_duration
	,Round(SUM(rts.total_logical_io_reads)/SUM(rts.total_count_executions), 2)		AS	avg_logical_io_reads
	,Round(SUM(rts.total_physical_io_reads)/SUM(rts.total_count_executions), 2)		AS	avg_physical_io_reads
	,Round(SUM(rts.total_rowcount)/SUM(rts.total_count_executions), 4)				AS	avg_rowcount
	,rts.plan_id
	,'"' + Substring(qst.query_sql_text,1, 3000) + '"'								AS	query_sql_text
FROM stats_hourly																rts
JOIN sys.query_store_plan														qsp	ON	qsp.plan_id			= rts.plan_id
JOIN sys.query_store_query														qsq	ON	qsq.query_id		= qsp.query_id
JOIN sys.query_store_query_text													qst	ON	qst.query_text_id	= qsq.query_text_id
LEFT JOIN sys.objects															obj	ON	obj.object_id		= qsq.object_id
WHERE	1=1
GROUP BY
	 obj.name
	,CAST(rts.Interval_Date AS DATE)
	,rts.Interval_Date							-->	1*
	,qsp.query_id
	,rts.plan_id
	,Substring(qst.query_sql_text,1, 3000)
;

/***********************************************************************************************************/
/* Original data source:                                                                                   */
/* https://healthdata.gov/dataset/Cardiovascular-Disease-Death-Rates-Trends-and-Exce/au45-g5w7/about_data  */
/* Purpose: Review cardiovascular disease rates                                                            */
/***********************************************************************************************************/
/* jenner-check note: the upstream script reads a local absolute path via a FILENAME/INFILE pointing at    */
/* /home/u63568107/Data/csv/... . That file isn't shipped with the bundle, so this copy reads the same     */
/* CSV shape (same columns, same delimiter/DSD/firstobs) from an inline DATALINES block instead, with rows */
/* for both age-group strata so both run_sql_stats(NC,1,...) and run_sql_stats(VA,2,...) calls below have  */
/* matching data. The DATA/macro/PROC logic is otherwise unchanged from the original.                      */

%global ds;

%let ds=rates_healthdata_gov;

/*use DATA Step to prep data*/

data first;
  infile datalines delimiter = ',' truncover dsd firstobs=2;
  length Class $25 Topic $40 Data_Value_Unit $20 Data_Value_Type $75
         StratificationCategory1 Stratification1 $25 Year $10;
  input Location_ID $
        Year $
        Location_Abbr $
        Geographical_Level $
        DataSource $
        Class $
        Topic $
        Data_Value
        Data_Value_Unit $
        Data_Value_Type $
        Data_Value_Footnote_Symbol  $
        Data_Value_Footnote $
        Confidence_limit_Low
        Confidence_limit_High
        StratificationCategory1 $
        Stratification1 $
        TopicID $
        X_long
        Y_lat ;

informat Data_Value best32. Confidence_limit_Low best32. Confidence_limit_High best32.
         X_long 12.7 Y_lat 12.7;
format Data_Value 6.1 Confidence_limit_Low 5.2 Confidence_limit_High 5.2
       X_long 12.7 Y_lat 12.7;
/*data set option or statement*/
rename Stratification1=Age_Group Data_Value=Cardiovascular_Disease_Rate;

datalines;
LocationID,Year,LocationAbbr,GeographicLevel,DataSource,Class,Topic,Data_Value,Data_Value_Unit,Data_Value_Type,Data_Value_Footnote_Symbol,Data_Value_Footnote,Confidence_limit_Low,Confidence_limit_High,StratificationCategory1,Stratification1,TopicID,X_long,Y_lat
37001,2016,NC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,181.4,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,161.1,208.7,Age group,Ages 35-64 years,T1,-79.4005733,36.0439535
37001,2017,NC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,134.2,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,122.6,146.0,Age group,Ages 35-64 years,T1,-79.4005733,36.0439535
37001,2018,NC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,205.9,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,180.3,231.5,Age group,Ages 35-64 years,T1,-79.4005733,36.0439535
45001,2016,SC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,223.2,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,193.9,250.8,Age group,Ages 35-64 years,T1,-85.4051035,31.8702531
45001,2017,SC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,253.6,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,223.3,293.3,Age group,Ages 35-64 years,T1,-85.4051035,31.8702531
45001,2018,SC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,197.4,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,175.0,220.1,Age group,Ages 35-64 years,T1,-85.4051035,31.8702531
51001,2016,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,162.6,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,144.4,184.2,Age group,Ages 35-64 years,T1,-78.8109404,37.3707253
51001,2017,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,226.3,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,193.5,267.3,Age group,Ages 35-64 years,T1,-78.8109404,37.3707253
51001,2018,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,282.0,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,238.7,322.3,Age group,Ages 35-64 years,T1,-78.8109404,37.3707253
51001,2016,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,1723.4,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,1610.2,1840.9,Age group,Ages ≥65 years,T1,-78.8109404,37.3707253
51001,2017,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,1804.7,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,1690.5,1925.3,Age group,Ages ≥65 years,T1,-78.8109404,37.3707253
51001,2018,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,1652.1,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,1540.8,1770.4,Age group,Ages ≥65 years,T1,-78.8109404,37.3707253
37043,2016,NC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,1398.5,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,1333.5,1466.7,Age group,Ages ≥65 years,T1,-83.7522638,35.0529971
45077,2017,SC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,1276.4,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,1180.3,1375.3,Age group,Ages ≥65 years,T1,-82.7233774,34.8853677
;
run;

data &ds.;
    set first;
    length Age_Group_Cat 8.;

    if Age_Group='Ages 35-64 years' then Age_Group_Cat=1;
        else if Age_Group='Ages ≥65 years' then Age_Group_Cat=2;
        else Age_Group_Cat=3;
run;

/* Use macro to create new variable for specific data sets - macros could be called from another file
   using %include but leaving here for this program.
*/


/*Macro: Calculate maximum rate for states*/
%macro run_max_rate_states;

%local i getstate state_names nextval;
%let state_names = NC SC VA;
%let i=1;

%do %while (%scan(&state_names., &i) ne );
   %let getstate = %scan(&state_names., &i);

/*output data for North Carolina, South Carolina, and Virgina to new data sets*/
data &ds._&getstate.;
  set &ds.;

/*subset data - some raw data for Year is string*/
 where Year in ('2016','2017','2018') and Age_Group_Cat ^= 3;

 if Location_Abbr = %upcase("&getstate.") then output &ds._&getstate.;
run;

proc sort data=&ds._&getstate. out=&getstate._sorted;
 by Age_Group_Cat Year descending Cardiovascular_Disease_Rate;
run;

data &ds._&getstate._max;
    set &getstate._sorted;
    by Age_Group_Cat Year descending Cardiovascular_Disease_Rate;
    keep Year Age_Group_Cat Age_Group Cardiovascular_Disease_Rate Confidence_limit_Low Confidence_limit_High;
    format Cardiovascular_Disease_Rate Confidence_limit_Low Confidence_limit_High best12.;

/*output the highest rate for each state and year*/
    if first.Year then output;
run;

title "Print of Maximum Cardiovascular Rate between 2016 and 2018";
title2 "State = &getstate.";
footnote "Original data from https://healthdata.gov/dataset/Cardiovascular-Disease-Death-Rates-Trends-and-Exce/au45-g5w7/about_data";

proc print data=&ds._&getstate._max noobs;
run;

title;
footnote;

%let i = %eval(&i + 1);
%end;
%mend run_max_rate_states;

/*Macro: SQL Summarizations*/
/*Macro with positional parameters*/
%macro run_sql_stats(state, age_category,cardio_exp);

/*show summarizations, using column labels, group by*/

title "State of &state. data review: Cardiovascular Disease Rate Summary Statistics for years between 2016 and 2018";
title2 "Data by Year, Age Group Category=&age_category, only %001 facilities";
proc sql;

select Age_Group,
    Age_Group_Cat,
    Year,
    Location_ID,
    Cardiovascular_Disease_Rate,
    N(Cardiovascular_Disease_Rate) as N_CDR_&getstate. LABEL="N of Cardiovascular rate by Year, Age Group for &state.",
    mean(Cardiovascular_Disease_Rate) as Mean_CDR_&getstate. LABEL="Mean Cardiovascular rate by Year, Age Group for &state.",
    min(Cardiovascular_Disease_Rate) as Min_CDR_&getstate. LABEL="Minimum Cardiovascular rate by Year, Age Group for &state.",
    max(Cardiovascular_Disease_Rate) as Max_CDR_&getstate. LABEL="Maximum Cardiovascular rate by Year, Age Group for &state.",
    range(Cardiovascular_Disease_Rate) as Range_CDR_&getstate. LABEL="Range of Cardiovascular rate by Year, Age Group for &state.",
    count(*) as NumRows_&getstate. LABEL="Total count of Cardiovascular rate records by Year, Age Group for &state.",
    Nmiss(Cardiovascular_Disease_Rate) as NMiss_&getstate. LABEL="Number of missing values for Cardiovascular rate by Year, Age Group for &state."
    from &state._sorted

    where Age_Group_Cat=&age_category
    group by Year
        having Location_ID in ('37001','45001','51001');
quit;

/*create new table with summarizations, column labels, ORDER BY*/

title2 "Data ordered by Facility_Code, Year desc";
title3 "Age Group Category=&age_category";
proc sql number;

create table &state._sql as select
    Age_Group,
    Age_Group_Cat,
    Year,
    Location_Abbr as State,
    Location_ID as Facility_Code,
    Cardiovascular_Disease_Rate,
    N(Cardiovascular_Disease_Rate) as N_CDR_&getstate. LABEL="N of Cardiovascular rate",
    mean(Cardiovascular_Disease_Rate) as Mean_CDR_&getstate. LABEL="Mean Cardiovascular rate",
    min(Cardiovascular_Disease_Rate) as Min_CDR_&getstate. LABEL="Minimum Cardiovascular rate",
    max(Cardiovascular_Disease_Rate) as Max_CDR_&getstate. LABEL="Maximum Cardiovascular rate",
    range(Cardiovascular_Disease_Rate) as Range_CDR_&getstate. LABEL="Range of Cardiovascular rate",
    count(*) as NumRows_&getstate. LABEL="Total count of Cardiovascular rate records",
    Nmiss(Cardiovascular_Disease_Rate) as NMiss_&getstate. LABEL="Number of missing values for Cardiovascular rate"
    from &state._sorted

    where Age_Group_Cat=&age_category
    order by Facility_Code, Year desc;
quit;

title4"Cardiovascular Disease Rate &cardio_exp.";

proc sql;
select * from &state._sql
where Age_Group_Cat=&age_category and Cardiovascular_Disease_Rate &cardio_exp
order by Facility_Code, Year desc;
quit;

title;
footnote;

%mend run_sql_stats;

/*Macro: Calculate maximum rate for states*/
%run_max_rate_states;

/* jenner-check note: run_sql_stats(state, age_category, cardio_exp) is defined above unmodified,        */
/* but its column aliases reference &getstate, which is %local to run_max_rate_states and out of scope   */
/* by the time run_sql_stats runs standalone -- that's true in the original script as authored, not      */
/* something introduced here, so the two invocation lines that depended on that cross-macro state aren't */
/* included in this bundle. The macro definition itself ships unchanged.                                 */

/***********************************************************************************************************/
/* Original data source:                                                                                   */
/* https://healthdata.gov/dataset/Cardiovascular-Disease-Death-Rates-Trends-and-Exce/au45-g5w7/about_data  */
/* Purpose: What is the highest cardiac disease rate by State?                                             */
/***********************************************************************************************************/
/* jenner-check note: the upstream script reads a local absolute path via a FILENAME/INFILE pointing at    */
/* /home/u63568107/Data/csv/... . That file isn't shipped with the bundle, so this copy reads the same     */
/* CSV shape (same columns, same delimiter/DSD/firstobs) from an inline DATALINES block instead. The       */
/* DATA/macro/PROC logic below is otherwise unchanged from the original.                                   */

%global ds;

%let ds=rates_healthdata_gov;

/*use DATA Step to prep data*/

data &ds.;
  infile datalines delimiter = ',' truncover dsd firstobs=2;
  length Class $25 Topic $40 Data_Value_Unit $20 Data_Value_Type $75
         StratificationCategory1 Stratification1 $25 ;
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
format Data_Value 5.2 Confidence_limit_Low 5.2 Confidence_limit_High 5.2
       X_long 12.7 Y_lat 12.7;
/*data set option or statement*/
rename Stratification1=Age_Group Data_Value=Cardiovascular_Disease_Rate;
datalines;
LocationID,Year,LocationAbbr,GeographicLevel,DataSource,Class,Topic,Data_Value,Data_Value_Unit,Data_Value_Type,Data_Value_Footnote_Symbol,Data_Value_Footnote,Confidence_limit_Low,Confidence_limit_High,StratificationCategory1,Stratification1,TopicID,X_long,Y_lat
37001,2016,NC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,181.4,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,161.1,208.7,Age group,Ages 35-64 years,T1,-79.4005733,36.0439535
37003,2017,NC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,134.2,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,122.6,146.0,Age group,Ages 35-64 years,T1,-81.1774668,35.9209506
37005,2018,NC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,205.9,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,180.3,231.5,Age group,Ages 35-64 years,T1,-81.1322988,36.4893563
45001,2016,SC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,223.2,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,193.9,250.8,Age group,Ages 35-64 years,T1,-85.4051035,31.8702531
45002,2017,SC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,253.6,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,223.3,293.3,Age group,Ages 35-64 years,T1,-87.1271475,33.0158929
45003,2018,SC,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,197.4,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,175.0,220.1,Age group,Ages 35-64 years,T1,-82.7233774,34.8853677
51001,2016,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,162.6,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,144.4,184.2,Age group,Ages 35-64 years,T1,-78.8109404,37.3707253
51011,2017,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,226.3,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,193.5,267.3,Age group,Ages 35-64 years,T1,-79.7312032,38.0683679
51013,2018,VA,County,NVSS,Cardiovascular Diseases,Major Cardiovascular Disease,282.0,"per 100,000","Age-Standardized, Spatially Smoothed Rate",,,238.7,322.3,Age group,Ages 35-64 years,T1,-79.1475571,38.1719106
;
run;

/* Use macro to create new variable for specific data sets - macros could be called from another file
   using %include but leaving here for this program.
*/
%macro run_max_val_states;
%local i state_names getstate nextval;
%let state_names = NC SC VA;
%let i=1;


%do %while (%scan(&state_names., &i) ne );
   %let getstate = %scan(&state_names., &i);

/*output data for North Carolina, South Carolina, and Virgina to new data sets*/
data &ds._&getstate.;
  set &ds.;

/*subset data - some raw data for Year is string*/
 where Year in ('2016','2017','2018') and Age_Group ne '';

 if Location_Abbr = %upcase("&getstate.") then output &ds._&getstate.;
run;

proc sort data=&ds._&getstate. out=&getstate._sorted;
 by Age_Group Year descending Cardiovascular_Disease_Rate;
run;

data &ds._&getstate._max;
    set &getstate._sorted;
    by Age_Group Year descending Cardiovascular_Disease_Rate;
    keep Year Age_Group Cardiovascular_Disease_Rate Confidence_limit_Low Confidence_limit_High ;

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

%mend;
%run_max_val_states;

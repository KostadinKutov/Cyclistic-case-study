let
    Source = Folder.Files("C:\path\to\Cyclistic_Capstone\Cyclistic_data_2025"),
    #"Filtered Hidden Files1" = Table.SelectRows(Source, each [Attributes]?[Hidden]? <> true),
    #"Invoke Custom Function1" = Table.AddColumn(#"Filtered Hidden Files1", "Transform File", each #"Transform File"([Content])),
    #"Renamed Columns1" = Table.RenameColumns(#"Invoke Custom Function1", {"Name", "Source.Name"}),
    #"Removed Other Columns1" = Table.SelectColumns(#"Renamed Columns1", {"Source.Name", "Transform File"}),
    #"Expanded Table Column1" = Table.ExpandTableColumn(#"Removed Other Columns1", "Transform File", Table.ColumnNames(#"Transform File"(#"Sample File"))),
    #"Changed Type" = Table.TransformColumnTypes(#"Expanded Table Column1",{{"Source.Name", type text}, {"ride_id", type text}, {"rideable_type", type text}, {"started_at", type datetime}, {"ended_at", type datetime}, {"start_station_name", type text}, {"start_station_id", type any}, {"end_station_name", type text}, {"end_station_id", type any}, {"start_lat", type number}, {"start_lng", type number}, {"end_lat", type number}, {"end_lng", type number}, {"member_casual", type text}}),
    #"Removed Columns" = Table.RemoveColumns(#"Changed Type",{"Source.Name", "start_station_name", "start_station_id", "end_station_name", "end_station_id", "start_lat", "start_lng", "end_lat", "end_lng"}),
    #"Removed Duplicates: ride_id" = Table.Distinct(#"Removed Columns", {"ride_id"}),
    #"Filtered Rows: started_at(removed 2024 data)" = Table.SelectRows(#"Removed Duplicates: ride_id", each [started_at] >= #datetime(2025, 1, 1, 0, 0, 0) and [started_at] < #datetime(2026, 1, 1, 0, 0, 0)),
    #"Added Column: ride_length_mins" = Table.AddColumn(#"Filtered Rows: started_at(removed 2024 data)", "ride_length_mins", each ([ended_at]-[started_at])*24*60),
    #"Changed Column: ride_length_mins to decimal" = Table.TransformColumnTypes(#"Added Column: ride_length_mins",{{"ride_length_mins", type number}}),
    #"Filtered Rows: ride_length_mins(removed negative values and values over 1440)" = Table.SelectRows(#"Changed Column: ride_length_mins to decimal", each [ride_length_mins] > 0 and [ride_length_mins] < 1440),
    #"Added Column: day_of_week_num" = Table.AddColumn(#"Filtered Rows: ride_length_mins(removed negative values and values over 1440)", "day_of_week_num", each Date.DayOfWeek([started_at], Day.Sunday) + 1, Int64.Type),
    #"Added Column: day_of_week_name" = Table.AddColumn(#"Added Column: day_of_week_num", "day_of_week_name", each Date.DayOfWeekName([started_at])),
    #"Added Column: month_num" = Table.AddColumn(#"Added Column: day_of_week_name", "month_num", each Date.Month([started_at]), Int64.Type),
    #"Added Column: month_name" = Table.AddColumn(#"Added Column: month_num", "month_name", each Date.MonthName([started_at])),
    #"Added Column: hour" = Table.AddColumn(#"Added Column: month_name", "hour", each Time.Hour([started_at]), Int64.Type),
    #"Removed Columns: started_at, ended_at" = Table.RemoveColumns(#"Added Column: hour",{"started_at", "ended_at"}),
    #"Capitalized Each Word" = Table.TransformColumns(#"Removed Columns: started_at, ended_at",{{"member_casual", Text.Proper, type text}})
in
    #"Capitalized Each Word"
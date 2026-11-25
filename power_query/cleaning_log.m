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

    Raw        = Table.RowCount(#"Expanded Table Column1"),
    AfterDedup = Table.RowCount(#"Removed Duplicates: ride_id"),
    After2025  = Table.RowCount(#"Filtered Rows: started_at(removed 2024 data)"),
    TooShort   = Table.RowCount(Table.SelectRows(#"Changed Column: ride_length_mins to decimal", each [ride_length_mins] <= 0)),
    TooLong    = Table.RowCount(Table.SelectRows(#"Changed Column: ride_length_mins to decimal", each [ride_length_mins] >= 1440)),
    Final      = Table.RowCount(#"Filtered Rows: ride_length_mins(removed negative values and values over 1440)"),
    Pct        = (n) => Number.Round(n / Raw * 100, 2)
in
    #table(
        type table [Step = text, #"Rows Removed" = Int64.Type, #"% of Raw" = number, #"Rows Remaining" = Int64.Type],
        {
            {"Raw data (12 files combined)", 0, 0, Raw},
            {"Duplicate ride_ids", Raw - AfterDedup, Pct(Raw - AfterDedup), AfterDedup},
            {"Rides not starting in 2025", AfterDedup - After2025, Pct(AfterDedup - After2025), After2025},
            {"Ride length <= 0 min", TooShort, Pct(TooShort), After2025 - TooShort},
            {"Ride length >= 24 hours", TooLong, Pct(TooLong), Final},
            {"TOTAL REMOVED", Raw - Final, Pct(Raw - Final), Final}
        }
    )
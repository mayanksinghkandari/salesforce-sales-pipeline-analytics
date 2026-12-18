let
  Source = Csv.Document(File.Contents(DataRoot & "\modeled\dim_stage.csv"), [Delimiter = ",", Columns = 6, QuoteStyle = QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"stage_key", Int64.Type}, {"stage_name", type text}, {"stage_category", type text}, {"stage_order", Int64.Type}, {"is_closed", Int64.Type}, {"is_won", Int64.Type}})
in
  #"Changed column type"

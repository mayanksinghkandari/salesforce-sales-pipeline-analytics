let
  Source = Csv.Document(File.Contents(DataRoot & "\modeled\dim_source.csv"), [Delimiter = ",", Columns = 2, QuoteStyle = QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"source_key", Int64.Type}, {"source_name", type text}})
in
  #"Changed column type"

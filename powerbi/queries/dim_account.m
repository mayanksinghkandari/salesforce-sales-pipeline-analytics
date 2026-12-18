let
  Source = Csv.Document(File.Contents(DataRoot & "\modeled\dim_account.csv"), [Delimiter = ",", Columns = 2, QuoteStyle = QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"account_key", Int64.Type}, {"account_id", type text}})
in
  #"Changed column type"

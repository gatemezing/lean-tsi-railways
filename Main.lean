import LeanTsiRailways.Export

/-- Print the site data (see `LeanTsiRailways.Export`). -/
def main : IO Unit := IO.println LeanTsiRailways.Export.siteData.render

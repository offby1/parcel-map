# King County Parcel Map

Static Leaflet app (no build, no backend) that queries King County's public ArcGIS
`KingCo_PropertyInfo` MapServer live from the browser (CORS is open).

Run: `python3 -m http.server 8765` then open http://localhost:8765/

- Layer 2 (Parcels): address, PIN, lot size, appraised land/improvement value, zoning, use.
- Layer 3 (Sales, last 3 yrs): price, buyer, seller.
- Owner of record is not in the map service; the panel links to the Assessor's eReal Property page.

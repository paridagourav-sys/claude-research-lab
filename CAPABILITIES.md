# What I use, and where

The tools behind my research and side projects. Each one has the job it did and a few lines of the code that did it, linked to the full file.

I'm a researcher, not a software engineer. I choose the question, direct AI coding tools (including Claude) to write the code, and check the output against the source.

| Tool | What I used it for | Project |
|---|---|---|
| [SQL and SQLite](#sql-and-sqlite) | Rerunning the figures behind published articles | Claude Research Lab |
| [edgartools](#edgartools) | Reading SEC filings, and fixing errors I found in the tool | Open source |
| [pandas](#pandas) | Grouping a fleet's records by place | Freight dashboard |
| [scikit-learn](#scikit-learn) | Forecasting district crop yields | AgroCast |
| [NumPy](#numpy) | Running that forecast without the training library | AgroCast |
| [Streamlit and Plotly](#streamlit-and-plotly) | Pages and charts a manager can use | Freight dashboard |
| [Pydantic](#pydantic) | Rejecting bad rows before they reach a chart | Freight dashboard |
| [FastAPI](#fastapi) | Answering a web page's request for a risk score | EcoRisk |
| [OR-Tools](#or-tools) | Planning delivery routes | Freight dashboard |
| [PuLP](#pulp) | Choosing which depots to keep open | Freight dashboard |

I also connect Claude to outside tools through MCP, a standard way of plugging apps into an AI model. I've used MCP servers other people built and haven't written one.

Every company, vehicle and figure in the freight dashboard is invented. Its results show a method and are not findings.

## Research

### SQL and SQLite

What share of their operating cash flow did five big AI spenders put into capital spending? This query adds up rolling 12-month totals. It gives 64% to September 2025 and 95% to September 2026, the figures in [the article](https://gouravparida.online/research/ai-build-out/).

```sql
trailing AS (
  SELECT
    calendar_quarter,
    SUM(capex) OVER w AS capex_12m,
    SUM(ocf)   OVER w AS ocf_12m,
    COUNT(*)   OVER w AS quarters
  FROM by_quarter
  WINDOW w AS (ORDER BY calendar_quarter ROWS BETWEEN 3 PRECEDING AND CURRENT ROW)
)
SELECT calendar_quarter, ROUND(100.0 * capex_12m / ocf_12m, 1) AS capex_pct_of_ocf
FROM trailing
WHERE quarters = 4
ORDER BY calendar_quarter;
```

[sql/02_capex_to_cash_flow.sql, lines 11–23](https://github.com/paridagourav-sys/claude-research-lab/blob/124ffc6fed825fced9b46f4ceb368ec0ab18ffac/sql/02_capex_to_cash_flow.sql#L11-L23)

Run it yourself with `python3 sql/run.py`.

### edgartools

[edgartools](https://github.com/dgunning/edgartools) is a Python library for reading SEC filings. I checked its output against the filings and reported what didn't match.

One case: Coca-Cola's 2026 proxy statement has eight proposals and the tool returned six. It treated two proposals as duplicates when their first 40 characters matched. The fix compares the whole description.

```diff
-        desc_key = description.lower()[:40]
+        desc_key = re.sub(r'\s+', ' ', description.lower())
```

[Pull request 2270](https://github.com/dgunning/edgartools/pull/2270), merged. Two more are merged: [2279](https://github.com/dgunning/edgartools/pull/2279) for board recommendations on the wrong proposals, and [2280](https://github.com/dgunning/edgartools/pull/2280) for fourth-quarter figures that repeated the full year. I wrote all three with an AI coding tool, Antigravity, as each pull request says.

The [case note on two CEOs](case-notes/two-ceos-one-name.md) shows how I check a tool against a filing.

## Data and forecasting

### pandas

Counts how many vehicles are heading to each town, and lists them.

```python
runs = (df.groupby(["sector", "town", "lat", "lon"], as_index=False)
        .agg(vehicles=("vehicle", "size"),
             vlist=("vehicle", lambda s: ", ".join(s)),
             path=("path", "first"), road=("road", "first")))
```

[lib/tonight.py, lines 72–75](https://github.com/paridagourav-sys/freight-ops-dashboard/blob/eab9b3afe7489be0aac358c136a95ccd295c75c3/lib/tonight.py#L72-L75)

### scikit-learn

[AgroCast](https://agrocast-gourav.vercel.app) forecasts crop yields from Government of India data. The model learned from years up to 2020 and was tested on the two after.

```python
model = RandomForestRegressor(
    n_estimators=60, max_depth=16, min_samples_leaf=4,
    n_jobs=-1, random_state=42)
model.fit(X_tr, y_tr)

pred = model.predict(X_te)
```

[train/train_model.py, lines 157–162](https://github.com/paridagourav-sys/agrocast/blob/821565acb38691eda3430b3f0bf95afa8dc1f4ab/train/train_model.py#L157-L162)

I compared it with a simple rule, "same as last year". On test rows with a recent harvest on record, the average miss was 0.905 tonnes per hectare for the model and 0.914 for the rule. That is a very small win.

### NumPy

The live site doesn't load scikit-learn. The trained model is saved as plain number arrays, and this loop walks each decision tree to its answer.

```python
while left[base + node] != -1:              # -1 marks a leaf
    fi = feat[base + node]
    if x[fi] <= thr[base + node]:
        node = int(left[base + node])
    else:
        node = int(right[base + node])
out[t] = val[base + node]
```

[infer.py, lines 36–42](https://github.com/paridagourav-sys/agrocast/blob/821565acb38691eda3430b3f0bf95afa8dc1f4ab/infer.py#L36-L42)

## Dashboards and web apps

### Streamlit and Plotly

Are the trucks running full? Plotly draws the spread of loads and Streamlit puts it on the page.

```python
fig = px.histogram(util.clip(50, 140), nbins=24,
                   labels={"value": "Payload utilisation (%)", "count": "Loads"})
fig.add_vline(x=100, line_dash="dot", line_color=theme.BAD,
              annotation_text="rated cap")
```

[views/10_Unit_Economics.py, lines 379–382](https://github.com/paridagourav-sys/freight-ops-dashboard/blob/eab9b3afe7489be0aac358c136a95ccd295c75c3/views/10_Unit_Economics.py#L379-L382)

```python
st.plotly_chart(fig, use_container_width=True)
```

[views/10_Unit_Economics.py, lines 387–387](https://github.com/paridagourav-sys/freight-ops-dashboard/blob/eab9b3afe7489be0aac358c136a95ccd295c75c3/views/10_Unit_Economics.py#L387-L387)

### Pydantic

Sets the rules a row of data must meet. An order with zero weight, or one due before it's ready, is refused.

```python
class Order(BaseModel):
    order_id: str
    customer_id: str
    origin: str
    destination: str
    weight_kg: float = Field(gt=0)
    volume_cbm: float = Field(gt=0)
    ready_time: datetime
    due_time: datetime
    priority: Literal["low", "standard", "high", "critical"] = "standard"

    @field_validator("due_time")
    @classmethod
    def due_after_ready(cls, v, info):
        ready = info.data.get("ready_time")
        if ready and v < ready:
            raise ValueError("due_time must be on/after ready_time")
        return v
```

[core/schemas.py, lines 17–34](https://github.com/paridagourav-sys/freight-ops-dashboard/blob/eab9b3afe7489be0aac358c136a95ccd295c75c3/core/schemas.py#L17-L34)

### FastAPI

[EcoRisk](https://ecorisk-gourav.vercel.app) scores weather risk on a freight route. This is the address the web page calls, with a check on what it was sent.

```python
@app.post("/api/lane-risk")
async def lane_risk(req: LaneRequest) -> dict:
    cargo = req.cargo_type.strip().lower()
    if cargo not in CARGO_TYPES:
        raise HTTPException(400, f"cargo_type must be one of {CARGO_TYPES}")
    if not req.origin.strip() or not req.destination.strip():
        raise HTTPException(400, "origin and destination are required")
    return await _assess_lane(req.origin, req.destination, cargo)
```

[main.py, lines 494–501](https://github.com/paridagourav-sys/ecorisk/blob/c44c4ae0c3af1ef1ef47c6035ee51d9e14e4c63c/main.py#L494-L501)

## Planning models

These two run on the invented freight data.

### OR-Tools

Plans routes so that no truck carries more than it can hold and each stop falls inside its time window. This line sets the weight limit. The planner runs from the code; no page in the public dashboard has a button for it yet.

```python
routing.AddDimensionWithVehicleCapacity(
    dem_idx, 0, [int(vehicle_cap_kg)] * max(1, n_vehicles), True, "Capacity")
```

[engine/vrp.py, lines 61–62](https://github.com/paridagourav-sys/freight-ops-dashboard/blob/eab9b3afe7489be0aac358c136a95ccd295c75c3/engine/vrp.py#L61-L62)

### PuLP

Weighs the fixed cost of each depot against the extra distance if it closes, then picks the cheapest set.

```python
prob = pulp.LpProblem("facility_location", pulp.LpMinimize)
y = {d: pulp.LpVariable(f"open_{d}", cat="Binary") for d in depots}
x = {(i, j): pulp.LpVariable(f"x_{i}_{j}", lowBound=0, upBound=1)
     for i in depots for j in depots}
prob += (pulp.lpSum(fixed[j] * y[j] for j in depots)
         + pulp.lpSum(cost[i, j] * x[i, j] for i in depots for j in depots))
```

[engine/network.py, lines 76–81](https://github.com/paridagourav-sys/freight-ops-dashboard/blob/eab9b3afe7489be0aac358c136a95ccd295c75c3/engine/network.py#L76-L81)

It needs PuLP 2.x and I've checked it on 2.9.0. With PuLP 4 the dashboard falls back to a simpler rule that closes one depot at most.

## What this doesn't show

- That I can write this code unaided. I can explain what each piece does, why it's there and how I checked it.
- Any business result. The freight data is invented and AgroCast is a side project.

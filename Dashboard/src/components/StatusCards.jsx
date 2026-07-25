export default function StatusCards({

status,
assets,
findings,
risk

}){


return (

<div className="cards">


<div className="card">

<h3>
ENGINE STATUS
</h3>

<p>
{status.engine || "Offline"}
</p>

</div>



<div className="card">

<h3>
ASSETS
</h3>

<p>
{assets.count || 0}
</p>

</div>



<div className="card">

<h3>
FINDINGS
</h3>

<p>
{findings.count || 0}
</p>

</div>



<div className="card">

<h3>
RISK EVENTS
</h3>

<p>
{risk.count || 0}
</p>

</div>


</div>

);


}
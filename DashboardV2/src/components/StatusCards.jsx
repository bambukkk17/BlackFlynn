// ==========================================
// BLACKFLYNN STATUS CARDS V6
// ==========================================


export default function StatusCards({

    assets,

    findings,

    risk,

    status

}){


return (

<div className="status-grid">


<div className="card">

<h3>
Assets
</h3>

<h1>

{
assets.count || 0
}

</h1>

</div>




<div className="card">

<h3>
Findings
</h3>

<h1>

{
findings.count || 0
}

</h1>

</div>





<div className="card">

<h3>
Risk Items
</h3>

<h1>

{
risk.count || 0
}

</h1>

</div>





<div className="card">

<h3>
Engine
</h3>

<h1>

{
status.engine || "Offline"
}

</h1>

</div>



</div>

);


}
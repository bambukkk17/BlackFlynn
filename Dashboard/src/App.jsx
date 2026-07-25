import {useEffect,useState} from "react";

import Header from "./components/Header";

import StatusCards from "./components/StatusCards";

import {
getStatus,
getAssets,
getFindings,
getRisk
}
from "./api/blackflynn";


import "./App.css";


function App(){


const [status,setStatus]=useState({});
const [assets,setAssets]=useState({});
const [findings,setFindings]=useState({});
const [risk,setRisk]=useState({});



useEffect(()=>{


async function load(){


setStatus(
await getStatus()
);


setAssets(
await getAssets()
);


setFindings(
await getFindings()
);


setRisk(
await getRisk()
);


}


load();


},[]);



return (

<div>


<Header />


<div className="dashboard">


<StatusCards

status={status}

assets={assets}

findings={findings}

risk={risk}

/>


<div className="section">


<h2>
System Information
</h2>


<p>
Platform:
BLACKFLYNN SECURITY GRID
</p>


<p>
API:
Connected
</p>


<p className="status">
Engine:
{status.engine}
</p>


</div>



<div className="section">


<h2>
Findings Summary
</h2>


<p>
Total Findings:
{findings.count || 0}
</p>


</div>


</div>


</div>

);


}


export default App;
const API="http://localhost:8080";


async function loadDashboard(){


let status =
await fetch(API+"/")
.then(r=>r.json());


document.getElementById("status")
.innerText =
status.Status;



let assets =
await fetch(API+"/assets")
.then(r=>r.json());


document.getElementById("assets")
.innerText =
assets.length;



let findings =
await fetch(API+"/findings")
.then(r=>r.json());


document.getElementById("findings")
.innerText =
findings.length;



let risk =
await fetch(API+"/risk")
.then(r=>r.json());


document.getElementById("risk")
.innerText =
risk.length;



let table =
document.getElementById("findingTable");


table.innerHTML="";



findings.forEach(f=>{


let row =
document.createElement("tr");


row.innerHTML=
`
<td>
${f.Finding}
</td>

<td>
${f.Severity}
</td>
`;



table.appendChild(row);



});



}



loadDashboard();
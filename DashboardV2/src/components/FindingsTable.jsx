// ==========================================
// BLACKFLYNN FINDINGS TABLE V6
// ==========================================


export default function FindingsTable({

    findings

}){


return (

<div>


<h2>
Security Findings
</h2>


<table>


<thead>

<tr>

<th>
Category
</th>


<th>
Port
</th>


<th>
Service
</th>


<th>
Target
</th>


</tr>

</thead>




<tbody>


{

(findings.findings || []).map(

(item,index)=>(


<tr key={index}>


<td>

{
item.Category
}

</td>


<td>

{
item.Port
}

</td>


<td>

{
item.Service
}

</td>


<td>

{
item.Target
}

</td>


</tr>


)


)


}



</tbody>


</table>


</div>

);


}
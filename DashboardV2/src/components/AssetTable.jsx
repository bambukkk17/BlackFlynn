// ==========================================
// BLACKFLYNN ASSET TABLE V6
// ==========================================


export default function AssetTable({

    assets

}){


return (

<div>


<h2>
Asset Inventory
</h2>



<table>


<thead>

<tr>

<th>
Target
</th>

<th>
Status
</th>

</tr>


</thead>



<tbody>


{

(assets.assets || []).map(

(asset,index)=>(


<tr key={index}>


<td>

{asset.target}

</td>


<td>

{asset.status}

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
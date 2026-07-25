import {
    PieChart,
    Pie,
    Cell,
    Tooltip,
    Legend
} from "recharts";


export default function RiskChart({risk}){


const data = [

{
name:"Risk Items",
value:risk?.count || 0
},

{
name:"Resolved",
value:0
}

];


return (

<div>

<h2>
Risk Overview
</h2>


<PieChart width={400} height={300}>

<Pie

data={data}

dataKey="value"

nameKey="name"

cx="50%"

cy="50%"

outerRadius={100}

label

>


{
data.map(
(entry,index)=>(

<Cell

key={index}

/>

)

)
}


</Pie>


<Tooltip />

<Legend />


</PieChart>


</div>

);


}
// ==========================================
// BLACKFLYNN RISK INTELLIGENCE PANEL V8
// ==========================================


export default function RiskPanel({ risk }) {


    const items = risk?.risk || [];



    const critical = items.filter(

        item => item.severity === "CRITICAL"

    ).length;



    const high = items.filter(

        item => item.severity === "HIGH"

    ).length;



    const medium = items.filter(

        item => item.severity === "MEDIUM"

    ).length;



    const low = items.filter(

        item => item.severity === "LOW"

    ).length;



    return (

        <div className="risk-panel">


            <h2>
                Risk Intelligence
            </h2>



            <div className="risk-summary">


                <div className="risk-card">

                    <h3>
                        Critical
                    </h3>

                    <h1>
                        {critical}
                    </h1>

                </div>



                <div className="risk-card">

                    <h3>
                        High
                    </h3>

                    <h1>
                        {high}
                    </h1>

                </div>



                <div className="risk-card">

                    <h3>
                        Medium
                    </h3>

                    <h1>
                        {medium}
                    </h1>

                </div>



                <div className="risk-card">

                    <h3>
                        Low
                    </h3>

                    <h1>
                        {low}
                    </h1>

                </div>


            </div>




            <table>


                <thead>

                    <tr>

                        <th>
                            Target
                        </th>

                        <th>
                            Service
                        </th>

                        <th>
                            Port
                        </th>

                        <th>
                            Severity
                        </th>

                        <th>
                            Score
                        </th>


                    </tr>

                </thead>



                <tbody>


                {

                    items.map(

                        (item,index)=>(


                            <tr key={index}>


                                <td>
                                    {item.target}
                                </td>


                                <td>
                                    {item.service}
                                </td>


                                <td>
                                    {item.port}
                                </td>


                                <td>
                                    {item.severity}
                                </td>


                                <td>
                                    {item.score}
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
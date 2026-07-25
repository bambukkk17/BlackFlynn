// ==========================================
// BLACKFLYNN SOC DASHBOARD V8
// Risk Intelligence Integration
// ==========================================


import { useEffect, useState } from "react";


// Components

import Header from "./components/Header";

import StatusCards from "./components/StatusCards";

import AssessmentControl from "./components/AssessmentControl";

import AssetTable from "./components/AssetTable";

import RiskPanel from "./components/RiskPanel";

import FindingsTable from "./components/FindingsTable";



// API

import {

    getStatus,

    getAssets,

    getFindings,

    getRisk

} from "./api/blackflynn";



import "./App.css";





function App(){



    const [status,setStatus] = useState({});

    const [assets,setAssets] = useState({});

    const [findings,setFindings] = useState({});

    const [risk,setRisk] = useState({});



    const [loading,setLoading] = useState(true);





    async function loadDashboard(){


        try{


            setLoading(true);



            const response = await Promise.all([



                getStatus(),


                getAssets(),


                getFindings(),


                getRisk()



            ]);




            setStatus(

                response[0]

            );



            setAssets(

                response[1]

            );



            setFindings(

                response[2]

            );



            setRisk(

                response[3]

            );



        }


        catch(error){


            console.error(

                "BLACKFLYNN DASHBOARD ERROR:",

                error

            );


        }


        finally{


            setLoading(false);


        }


    }







    useEffect(()=>{


        loadDashboard();



        const interval = setInterval(


            loadDashboard,


            30000


        );



        return ()=>clearInterval(interval);



    },[]);








    return (

        <div className="dashboard">


            <Header />



            <main>



                {

                    loading &&

                    <div className="loading">

                        Loading BLACKFLYNN intelligence...

                    </div>

                }






                <section className="section">


                    <StatusCards


                        status={status}


                        assets={assets}


                        findings={findings}


                        risk={risk}


                    />


                </section>







                <section className="section">


                    <AssessmentControl />


                </section>







                <section className="section">


                    <AssetTable


                        assets={assets}


                    />


                </section>







                <section className="section">


                    <RiskPanel


                        risk={risk}


                    />


                </section>







                <section className="section">


                    <FindingsTable


                        findings={findings}


                    />


                </section>





            </main>



        </div>

    );


}





export default App;
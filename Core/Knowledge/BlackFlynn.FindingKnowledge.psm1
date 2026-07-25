# ==========================================
# BLACKFLYNN FINDING KNOWLEDGE ENGINE V1
# ==========================================


function Get-BFFindingKnowledge {


param(
[string]$Finding
)


$Finding=$Finding.ToLower()


if($Finding -match "smb")
{

return @{
Finding="SMB Exposure"
Tools=@(
"nmap",
"smbmap",
"enum4linux",
"nuclei"
)
Reason="SMB service discovery, enumeration and vulnerability validation"
Priority="High"
}

}



if($Finding -match "rpc")
{

return @{
Finding="RPC Exposure"
Tools=@(
"nmap",
"rpcclient",
"rpcinfo"
)
Reason="RPC service discovery and enumeration"
Priority="Medium"
}

}



if($Finding -match "web")
{

return @{
Finding="Web Exposure"
Tools=@(
"burp",
"gobuster",
"nuclei",
"nikto"
)
Reason="Web application security assessment"
Priority="High"
}

}



return @{

Finding=$Finding

Tools=@(
"nmap"
)

Reason="General assessment"

Priority="Low"

}


}



Export-ModuleMember -Function Get-BFFindingKnowledge
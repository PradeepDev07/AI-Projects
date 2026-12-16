import React from "react";
import {AbsoluteFill, interpolate, Sequence, useCurrentFrame} from "remotion";

const BG="#070B18", BLUE="#48C8FF", PURPLE="#A78BFA", GREEN="#62E6B5", WHITE="#F4F7FF", MUTED="#9AA9C5";
type Chapter={title:string;kicker:string;body:string;visual:string};
const chapters:Chapter[]=[
{title:"HOW DOES THE INTERNET WORK?",kicker:"A 10-MINUTE JOURNEY",body:"Every tap starts a journey through a planet-sized network.",visual:"globe"},
{title:"A NETWORK OF NETWORKS",kicker:"01 · THE INTERNET",body:"The internet is not one giant computer. It is millions of connected private, public, academic and business networks that agree on shared communication rules.",visual:"network"},
{title:"YOUR DEVICE NEEDS AN ADDRESS",kicker:"02 · IP ADDRESSES",body:"An IP address identifies an endpoint on a network so data can be delivered to the right destination. Routers use these addresses to move packets between networks.",visual:"ip"},
{title:"DNS IS THE INTERNET'S CONTACTS",kicker:"03 · DOMAIN NAME SYSTEM",body:"People remember names like example.com. Computers route traffic using IP addresses. DNS looks up the address associated with a domain name.",visual:"dns"},
{title:"A SECURE CONNECTION",kicker:"04 · TCP + HTTPS",body:"TCP can establish a reliable connection and keep data ordered. HTTPS uses TLS to encrypt traffic and authenticate the server, helping protect information in transit.",visual:"tls"},
{title:"DATA TRAVELS IN PACKETS",kicker:"05 · ROUTERS",body:"A message is split into smaller packets. Each packet carries addressing information. Routers forward packets hop by hop; different packets can take different routes.",visual:"packets"},
{title:"THE SERVER ANSWERS",kicker:"06 · DATA CENTERS",body:"A server is a computer running software that responds to requests. It may fetch data from memory, a database, or another service before sending a response.",visual:"server"},
{title:"THE WEB: REQUEST → RESPONSE",kicker:"07 · HTTP",body:"Your browser sends an HTTP request for a resource. The server replies with a status code, headers and often a body containing HTML, JSON, an image or other data.",visual:"http"},
{title:"WHY VIDEO DOESN'T COME FROM ONE PLACE",kicker:"08 · STREAMING + CDN",body:"Video platforms encode multiple quality levels and deliver small segments. A nearby content delivery network cache can serve popular content faster and reduce long-distance traffic.",visual:"cdn"},
{title:"WI-FI IS NOT THE INTERNET",kicker:"09 · ACCESS NETWORKS",body:"Wi-Fi connects your device to a local router. Fibre, cable or mobile networks connect that router or phone to an internet service provider and onward to other networks.",visual:"wifi"},
{title:"ONE TAP. MANY NETWORKS.",kicker:"10 · THE COMPLETE JOURNEY",body:"Tap a link → DNS finds an address → your device connects securely → packets cross routers → a server responds → your browser assembles the result. That's the internet at work.",visual:"journey"}
];
const secs=[45,60,60,60,60,60,60,60,60,45,30], lens=secs.map(s=>s*30), starts=lens.map((_,i)=>lens.slice(0,i).reduce((a,b)=>a+b,0));
const panel:React.CSSProperties={padding:"28px 30px",border:"2px solid #34506f",borderRadius:20,background:"linear-gradient(145deg,#14213b,#0d1428)",color:WHITE,fontSize:25,textAlign:"center",fontWeight:700};
const Visual:React.FC<{kind:string}>=({kind})=>{
 const f=useCurrentFrame();
 if(["globe","network","journey"].includes(kind))return <svg viewBox="0 0 900 600" width="100%" height="100%">
 <circle cx="450" cy="300" r="210" fill="none" stroke={BLUE} strokeDasharray="7 16" strokeWidth="3" opacity=".6"/>
 <circle cx="450" cy="300" r="145" fill="none" stroke={PURPLE} strokeWidth="2" opacity=".35"/>
 {Array.from({length:22},(_,i)=>{const x=100+(i*137)%700,y=70+(i*83)%450;return <g key={i}><line x1="450" y1="300" x2={x} y2={y} stroke={i%3===0?PURPLE:BLUE} opacity=".2" strokeWidth="2"/><circle cx={x} cy={y} r="10" fill={i%3===0?PURPLE:BLUE}/></g>})}
 <circle cx={130+(f*5)%640} cy="300" r="12" fill={GREEN}/>
 <text x="450" y="555" fill={MUTED} textAnchor="middle" fontSize="25">CONNECTED NETWORKS · ROUTERS · SERVERS</text></svg>;
 if(["ip","dns","http"].includes(kind)){const labels=kind==="ip"?["YOUR DEVICE","192.0.2.10","ROUTER"]:kind==="dns"?["example.com","DNS LOOKUP","203.0.113.20"]:["BROWSER","HTTP REQUEST","WEB SERVER"];return <div style={{display:"flex",gap:14,justifyContent:"center",alignItems:"center",flexWrap:"wrap"}}>{labels.map((s,i)=><React.Fragment key={s}><div style={{...panel,color:i===1?GREEN:BLUE}}>{s}</div>{i<2&&<div style={{fontSize:42,color:PURPLE}}>→</div>}</React.Fragment>)}</div>}
 if(kind==="tls")return <div style={{fontSize:230,color:GREEN,textShadow:"0 0 50px #62E6B566"}}>▣</div>;
 if(kind==="packets")return <div style={{width:"100%",height:390,position:"relative"}}><div style={{position:"absolute",top:0,color:WHITE,fontSize:24}}>SOURCE DEVICE</div><div style={{position:"absolute",bottom:0,right:0,color:WHITE,fontSize:24}}>DESTINATION SERVER</div>{Array.from({length:9},(_,i)=><div key={i} style={{position:"absolute",left:`${(f*1.8+i*11)%88}%`,top:55+i*34,width:68,height:25,borderRadius:6,background:i%2?PURPLE:BLUE,boxShadow:"0 0 24px #48c8ff77"}}/>)}</div>;
 if(["server","cdn"].includes(kind))return <div style={{display:"flex",gap:24}}>{Array.from({length:3},(_,i)=><div key={i} style={{width:150,height:290,border:`3px solid ${BLUE}`,borderRadius:16,padding:15,background:"#101b31"}}>{Array.from({length:5},(_,j)=><div key={j} style={{height:34,marginBottom:13,borderRadius:6,background:j===(Math.floor(f/8)+i)%5?GREEN:"#1A2944",border:"1px solid #34506f"}}/>)}</div>)}</div>;
 return <div style={{fontSize:190,color:BLUE}}>⌁</div>;
};
const Scene:React.FC<{item:Chapter;index:number;duration:number}>=({item,index,duration})=>{
 const f=useCurrentFrame(),opacity=interpolate(f,[0,18,duration-20,duration],[0,1,1,0],{extrapolateLeft:"clamp",extrapolateRight:"clamp"}),rise=interpolate(f,[0,20],[55,0],{extrapolateLeft:"clamp",extrapolateRight:"clamp"});
 return <AbsoluteFill style={{background:BG,color:WHITE,opacity,padding:"100px 76px",fontFamily:"Arial,sans-serif",justifyContent:"space-between"}}>
 <div style={{display:"flex",justifyContent:"space-between",fontSize:22,color:MUTED,letterSpacing:4}}><span>INTERNET EXPLAINED</span><span>{String(index).padStart(2,"0")} / 10</span></div>
 <div style={{transform:`translateY(${rise}px)`}}><div style={{color:BLUE,fontSize:24,fontWeight:700,letterSpacing:5,marginBottom:28}}>{item.kicker}</div><div style={{fontSize:index===0?78:66,lineHeight:1.08,fontWeight:800,letterSpacing:-2,maxWidth:900}}>{item.title}</div></div>
 <div style={{height:590,display:"flex",alignItems:"center",justifyContent:"center"}}><Visual kind={item.visual}/></div>
 <div style={{fontSize:30,lineHeight:1.45,color:"#D6E1F5",maxWidth:900,minHeight:210}}>{item.body}</div>
 <div style={{height:7,background:"#1C2B45",borderRadius:8,overflow:"hidden"}}><div style={{height:"100%",width:`${Math.min(100,f/duration*100)}%`,background:`linear-gradient(90deg,${BLUE},${PURPLE})`}}/></div>
 </AbsoluteFill>;
};
export const InternetExplainer:React.FC=()=> <AbsoluteFill style={{background:BG}}>{chapters.map((item,i)=><Sequence key={item.kicker} from={starts[i]} durationInFrames={lens[i]}><Scene item={item} index={i} duration={lens[i]}/></Sequence>)}</AbsoluteFill>;
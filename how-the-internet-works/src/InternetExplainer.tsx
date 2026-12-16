import React from "react";
import {AbsoluteFill, Audio, interpolate, Sequence, staticFile, useCurrentFrame} from "remotion";

const BG="#070B18", BLUE="#48C8FF", PURPLE="#A78BFA", GREEN="#62E6B5", WHITE="#F4F7FF", MUTED="#9AA9C5";
type Chapter={title:string;kicker:string;body:string;visual:string};
const chapters:Chapter[]=[
{title:"HOW DOES THE INTERNET WORK?",kicker:"A 30-MINUTE JOURNEY",body:"Every tap starts a journey through a planet-sized network. Follow the data, one step at a time.",visual:"globe"},
{title:"A NETWORK OF NETWORKS",kicker:"01 · THE INTERNET",body:"The internet connects home, business, university, mobile and cloud networks through shared standards and physical infrastructure.",visual:"network"},
{title:"YOUR DEVICE NEEDS AN ADDRESS",kicker:"02 · IP ADDRESSES",body:"IP addressing gives packets a destination. Explore IPv4, IPv6, private networks, public addresses and network address translation.",visual:"ip"},
{title:"DNS IS THE INTERNET'S CONTACTS",kicker:"03 · DOMAIN NAME SYSTEM",body:"DNS resolves memorable domain names into records that help clients locate services. Caching makes repeat lookups faster.",visual:"dns"},
{title:"A SECURE CONNECTION",kicker:"04 · TCP, QUIC + HTTPS",body:"Transport protocols move data between applications. TLS helps authenticate servers and encrypts web traffic in transit.",visual:"tls"},
{title:"DATA TRAVELS IN PACKETS",kicker:"05 · ROUTERS + ROUTING",body:"Packets cross multiple links and routers. Routing tables, next hops, peering and congestion shape their journey.",visual:"packets"},
{title:"THE SERVER ANSWERS",kicker:"06 · SERVERS + CLOUD",body:"Applications run across servers, storage, databases, load balancers and data centres to respond to requests.",visual:"server"},
{title:"THE WEB: REQUEST → RESPONSE",kicker:"07 · HTTP IN PRACTICE",body:"Browsers use HTTP methods, headers, status codes, cookies and caching to exchange resources with web servers.",visual:"http"},
{title:"WHY VIDEO USES CDNS",kicker:"08 · STREAMING + EDGE",body:"Adaptive bitrate streaming, segmented media and content delivery networks help video reach viewers efficiently.",visual:"cdn"},
{title:"WI-FI IS NOT THE INTERNET",kicker:"09 · ACCESS NETWORKS",body:"Wi-Fi, Ethernet and mobile radio connect devices to access networks. Internet service providers carry traffic onward.",visual:"wifi"},
{title:"ONE TAP. MANY NETWORKS.",kicker:"10 · THE COMPLETE JOURNEY",body:"DNS, connection setup, encryption, routing, application processing and browser rendering work together in a fraction of a second.",visual:"journey"}
];
const secs=[150,165,165,165,165,165,165,165,165,165,165], lens=secs.map(s=>s*30), starts=lens.map((_,i)=>lens.slice(0,i).reduce((a,b)=>a+b,0));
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
export const InternetExplainer:React.FC=()=> <AbsoluteFill style={{background:BG}}>
 <Audio src={staticFile("voiceover.wav")} volume={1}/>
 {chapters.map((item,i)=><Sequence key={item.kicker} from={starts[i]} durationInFrames={lens[i]}><Scene item={item} index={i} duration={lens[i]}/></Sequence>)}
 </AbsoluteFill>;

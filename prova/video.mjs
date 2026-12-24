// comanda il gioco dentro l'app (solo versione di prova) e riporta cosa succede al video con premio
import {execSync} from 'node:child_process';
const sh=c=>{try{return execSync(c,{encoding:'utf8',stdio:['ignore','pipe','ignore']}).trim()}catch(e){return ''}},nap=ms=>new Promise(r=>setTimeout(r,ms)),dice=(t,x)=>console.log('::notice title='+t+'::'+String(x).replace(/%/g,'%25').replace(/\n/g,'~').slice(0,900));
sh('adb forward tcp:9333 localabstract:webview_devtools_remote_'+sh('adb shell pidof com.mardeirelitti.gioco'));
const l=await(await fetch('http://127.0.0.1:9333/json')).json(),p=l.find(x=>x.type=='page'&&/localhost/.test(x.url));const w=new WebSocket(p.webSocketDebuggerUrl);await new Promise(r=>w.onopen=r);
let n=0;const att={};w.onmessage=m=>{const d=JSON.parse(m.data);att[d.id]&&att[d.id](d.result)};
const js=(e,ms=60000)=>Promise.race([new Promise(r=>{const i=++n;att[i]=x=>r(x.exceptionDetails?'ERRORE '+(x.exceptionDetails.exception?.description||''):x.result.value);w.send(JSON.stringify({id:i,method:'Runtime.evaluate',params:{expression:e,awaitPromise:true,returnByValue:true}}))}),nap(ms).then(()=>'tempo scaduto')]);
dice('impostazioni',await js('"versione "+APPV+" "+JSON.stringify(PUBB)+" pronto:"+AD.ready+" motivo:"+(AD.why||"")'));
dice('avvio',await js('(async()=>{PUBB.rew=1;closeModal();welcomeOn=false;hide();shop();return (await adStart())+" "+(AD.why||"")})()'));
await js('window.prima=wallet.o;window.dopo="in corso";(()=>{const b=[...document.querySelectorAll(".shopc .item button")][0];adReward(b).then(()=>dopo="finito")})();1');
let s='';for(let i=0;i<14;i++){await nap(3000);const a=sh('adb shell dumpsys activity activities | grep -m1 topResumedActivity').match(/\/([\w.]+)/);s+=' '+(a?a[1].split('.').pop():'?');if(i==4)sh('adb exec-out screencap -p > prova/esito/6_video.png');if(/AdActivity/.test(s)&&i==12)sh('adb shell input keyevent 4')}
dice('schermate video',s);dice('esito',await js('dopo+" ori "+prima+"->"+wallet.o+" avviso:"+[...document.querySelectorAll("[id*=toast],[class*=toast]")].map(e=>e.textContent).join("|")',8000));
dice('interstitial',await js('Capacitor.Plugins.AdMob.prepareInterstitial(adOpt("","1033173712")).then(r=>"caricato "+JSON.stringify(r),e=>"errore "+e.code+" "+e.message)'));process.exit(0);

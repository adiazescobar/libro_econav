<script>
(function esperar(){ if(!(window.MathJax&&MathJax.Hub&&MathJax.Hub.Queue)) return setTimeout(esperar,200);
MathJax.Hub.Queue(function(){ setTimeout(function(){
 var r=[], tot=0;
 document.querySelectorAll(".MJXc-display").forEach(function(e){ tot++; var m=e.querySelector(".mjx-math")||e.firstElementChild; var w=m?m.getBoundingClientRect().width:0; var c=e.getBoundingClientRect().width;
   if(w>c+2){ var s=e.nextElementSibling; var src=(s&&s.tagName=="SCRIPT")?s.textContent:""; r.push(Math.round(w)+"/"+Math.round(c)+" :: "+src.replace(/\s+/g," ").slice(0,90)); } });
 var d=document.createElement("pre"); d.id="REPORTE"; d.textContent="TOTAL="+tot+" ANCHAS="+r.length+"\n"+r.join("\n"); document.body.appendChild(d); },500); }); })();
</script>

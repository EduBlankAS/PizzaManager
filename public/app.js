document.querySelectorAll('[data-confirm]').forEach(b=>b.addEventListener('click',e=>{if(!confirm(b.dataset.confirm))e.preventDefault()}));
const qty=[...document.querySelectorAll('[data-price]')], total=document.querySelector('#order-total');
function update(){if(total)total.textContent=qty.reduce((sum,i)=>sum+Number(i.value||0)*Number(i.dataset.price),0).toLocaleString('pt-BR',{style:'currency',currency:'BRL'});}
qty.forEach(i=>i.addEventListener('input',update));update();

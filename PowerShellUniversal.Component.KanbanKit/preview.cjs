const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const root = __dirname;
const assets = {
    '/react.js': path.join(root, 'node_modules/react/umd/react.development.js'),
    '/react-dom.js': path.join(root, 'node_modules/react-dom/umd/react-dom.development.js')
};
const html = `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Kanban Kit Preview</title><style>body{margin:0;font-family:"Segoe UI",sans-serif;display:flex;flex-direction:column;height:100dvh}nav{display:flex;flex-wrap:wrap;gap:12px;padding:12px;align-items:center;flex-shrink:0}select{padding:6px}#app{width:100%;flex:1;min-height:0}</style>
</head><body><nav><strong>Kanban Kit</strong><select id="preset" aria-label="Preset"><option>Trello</option><option>ClickUp</option><option>InfiniteScroll</option></select><label><input id="readonly" type="checkbox">Read only</label></nav><main id="app"></main>
<script src="/react.js"></script><script src="/react-dom.js"></script><script>
window.react=React; window.reactdom=ReactDOM;
const subscriptions=new Map(); window.changes=[]; window.requests=[];window.events=[];
window.receiveUpdate=(id,state)=>subscriptions.forEach(subscription=>{if(subscription.id===id)subscription.callback(id,{type:'setState',state})});
window.UniversalDashboard={components:[],register(type,component){this.components.push({type,component})},
subscribe(id,callback){const key=Symbol();subscriptions.set(key,{id,callback});return key},unsubscribe(key){subscriptions.delete(key)},
publish(){},postWithHeaders(url,payload,callback){const event=JSON.parse(payload);
events.push({name:url.split('/').pop(),...event});
if(url.endsWith('/change')){changes.push(event);callback({});return}
if(url.endsWith('/load')){requests.push(event);const total=80;const cards=Array.from({length:Math.min(event.pageSize,total-event.offset)},(_,index)=>({id:event.columnId+'-page-'+(event.offset+index),title:'Loaded task '+(event.offset+index+1),content:{priority:'medium'}}));
setTimeout(()=>{receiveUpdate(event.componentId,{loadResult:{requestId:event.requestId,columnId:event.columnId,cards,totalChildrenCount:total}});callback({})},100);return}
callback({})}};
</script><script src="/bundle.js"></script><script>
const board={root:{title:'Board',children:['todo','doing','done']},todo:{title:'To do',children:['first','second'],content:{color:'#0c66e4'}},doing:{title:'In progress',children:[],content:{color:'#d49b0b'}},done:{title:'Done',children:[],content:{color:'#21834d'}},first:{title:'Plan the next release',content:{description:'Confirm the scope and owners.',priority:'high',assignee:'Alex',labels:[{text:'Planning',color:'#ccebdc'}]}},second:{title:'Review the component',content:{priority:'low',assignee:'Sam'}}};
const app=ReactDOM.createRoot(document.getElementById('app'));
window.renderBoard=(overrides={})=>{const preset=document.getElementById('preset').value;const data=JSON.parse(JSON.stringify(board));if(preset==='InfiniteScroll')data.todo.totalChildrenCount=80;
app.render(React.createElement(UniversalDashboard.components[0].component,{id:'preview',__version:Math.random().toString(),key:preset+'-'+document.getElementById('readonly').checked,data,preset,viewOnly:document.getElementById('readonly').checked,height:'100%',onChange:{endpoint:true,name:'change'},onLoadMore:{endpoint:true,name:'load'},...overrides}))};
document.getElementById('preset').onchange=()=>renderBoard();document.getElementById('readonly').onchange=()=>renderBoard();renderBoard();
</script></body></html>`;

const server = http.createServer((request, response) => {
    const url = new URL(request.url, 'http://localhost');
    if (url.pathname === '/') {
        response.setHeader('Content-Type', 'text/html; charset=utf-8');
        response.end(html);
        return;
    }
    const file = url.pathname === '/bundle.js'
        ? path.join(root, 'public', fs.readdirSync(path.join(root, 'public')).find(name => /^index\..*\.bundle\.js$/.test(name)) || 'missing')
        : assets[url.pathname];
    if (!file || !fs.existsSync(file)) { response.writeHead(404); response.end(); return; }
    response.setHeader('Content-Type', 'text/javascript');
    fs.createReadStream(file).pipe(response);
});
server.on('error', error => {
    if (error.code === 'EADDRINUSE') server.listen(0, '127.0.0.1');
    else throw error;
});
server.on('listening', () => console.log('Kanban preview: http://127.0.0.1:' + server.address().port));
server.listen(Number(process.env.PORT || 5173), '127.0.0.1');
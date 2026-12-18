import React, { useEffect, useRef, useState } from 'react';
import { Kanban, dropHandler, dropColumnHandler } from 'react-kanban-kit';
import { withComponentFeatures } from 'universal-dashboard';
import { Calendar, Check, ChevronLeft, ChevronRight, Flag, Pencil, Plus, RotateCw, User, X } from 'lucide-react';
import './KanbanKit.css';

const newId = () => globalThis.crypto?.randomUUID?.() || `${Date.now().toString(36)}-${Math.random().toString(36).slice(2)}`;

export const libraryOptionNames = [
    'dataSource', 'configMap', 'viewOnly', 'loadMore', 'renderSkeletonCard', 'renderColumnHeader',
    'renderCardDragIndicator', 'renderCardDragPreview', 'renderColumnDragIndicator', 'renderColumnDragPreview', 'renderColumnFooter',
    'renderListFooter', 'allowListFooter', 'renderColumnAdder', 'allowColumnAdder', 'allowColumnDrag',
    'renderColumnWrapper', 'columnWrapperStyle', 'columnHeaderStyle', 'columnListContentStyle',
    'columnListContentClassName', 'columnWrapperClassName', 'columnHeaderClassName', 'columnClassName',
    'columnStyle', 'rootStyle', 'rootClassName', 'cardWrapperStyle', 'cardWrapperClassName', 'virtualization',
    'cardsGap', 'onScroll', 'onColumnMove', 'onCardMove', 'onColumnClick', 'onCardClick',
    'onCardDndStateChange', 'onColumnDndStateChange'
];

const resolve = (value, ...args) => typeof value === 'function' ? value(...args) : value;
const collapsed = column => Boolean(column.content?.collapsed ?? column.content?.isExpanded);
const adjustCount = (item, delta) => ({ ...item, totalChildrenCount: Math.max(0, item.totalChildrenCount + delta),
    ...(item.totalItemsCount === undefined ? {} : { totalItemsCount: Math.max(0, item.totalItemsCount + delta) }) });
const eventState = state => Object.fromEntries(Object.entries(state).filter(([name]) => name !== 'container'));

function SkeletonCard({ column, index, loadMore, renderContent }) {
    const element = useRef(null);
    useEffect(() => {
        const observer = new IntersectionObserver(entries => {
            if (entries.some(entry => entry.isIntersecting)) loadMore(column.id);
        }, { root: element.current?.closest('.rkk-column-content-list') });
        if (element.current) observer.observe(element.current);
        return () => observer.disconnect();
    }, [column.id, loadMore]);
    return <div ref={element} className="ukk-loading-card" aria-label="Loading card">
        {renderContent ? renderContent({ column, index }) : <div className="ukk-skeleton"><span /><span /><span /></div>}
    </div>;
}

export function normalizeBoard(source) {
    const board = {};
    Object.entries(source || {}).forEach(([id, item]) => {
        board[id] = { ...item, id, children: [...(item.children || [])],
            totalChildrenCount: item.totalChildrenCount ?? (item.children || []).length,
            type: item.type || 'card' };
    });
    if (!board.root) throw new Error('Data must contain a root item.');
    const seen = new Set(['root']);
    board.root.children.forEach(columnId => {
        const column = board[columnId];
        if (!column || seen.has(columnId)) throw new Error(`Invalid or duplicate column: ${columnId}`);
        seen.add(columnId);
        column.parentId = 'root';
        column.children.forEach(cardId => {
            if (!board[cardId] || seen.has(cardId)) throw new Error(`Invalid or duplicate card: ${cardId}`);
            seen.add(cardId);
            board[cardId].parentId = columnId;
        });
        column.totalChildrenCount = Math.max(column.children.length, column.totalChildrenCount);
    });
    return board;
}

function InlineTitle({ title, label, onSave, onCancel, multiline = false }) {
    const [value, setValue] = useState(title || '');
    const Input = multiline ? 'textarea' : 'input';
    const submit = event => {
        event.preventDefault();
        if (value.trim()) onSave(value.trim());
    };
    return <form className="ukk-editor" onSubmit={submit} onClick={event => event.stopPropagation()}
        onPointerDown={event => event.stopPropagation()} onDragStart={event => event.preventDefault()}>
        <Input autoFocus aria-label={label} value={value} rows={multiline ? 3 : undefined}
            onChange={event => setValue(event.target.value)} onKeyDown={event => {
                if (event.key === 'Escape') { event.preventDefault(); onCancel(); }
                if (event.key === 'Enter' && (!multiline || !event.shiftKey)) submit(event);
            }} />
        <div className="ukk-editor-actions">
            <button type="submit" title="Save" aria-label="Save" disabled={!value.trim()}><Check size={16} /></button>
            <button type="button" title="Cancel" aria-label="Cancel" onClick={onCancel}><X size={16} /></button>
        </div>
    </form>;
}

function CardEditor({ card, onSave, onCancel }) {
    const [value, setValue] = useState({
        title: card.title || '',
        description: card.content?.description || '',
        priority: card.content?.priority || '',
        assignee: card.content?.assignee || '',
        dueDate: card.content?.dueDate || '',
        category: card.content?.category || ''
    });
    const update = (field, next) => setValue(current => ({ ...current, [field]: next }));
    const submit = event => {
        event.preventDefault();
        event.stopPropagation();
        if (value.title.trim()) onSave(value);
    };
    return <form className="ukk-card-editor" onSubmit={submit} onClick={event => event.stopPropagation()}
        onPointerDown={event => event.stopPropagation()} onDragStart={event => event.preventDefault()}>
        <label>Title<input autoFocus aria-label="Card title" value={value.title} onChange={event => update('title', event.target.value)} /></label>
        <label>Description<textarea aria-label="Card description" value={value.description} rows={3} onChange={event => update('description', event.target.value)} /></label>
        <div className="ukk-card-editor-grid">
            <label>Priority<select aria-label="Card priority" value={value.priority} onChange={event => update('priority', event.target.value)}>
                <option value="">None</option><option value="low">Low</option><option value="medium">Medium</option>
                <option value="high">High</option><option value="urgent">Urgent</option>
            </select></label>
            <label>Assignee<input aria-label="Card assignee" value={value.assignee} onChange={event => update('assignee', event.target.value)} /></label>
            <label>Due date<input aria-label="Card due date" type="date" value={value.dueDate} onChange={event => update('dueDate', event.target.value)} /></label>
            <label>Category<input aria-label="Card category" value={value.category} onChange={event => update('category', event.target.value)} /></label>
        </div>
        <div className="ukk-editor-actions">
            <button type="submit" title="Save" aria-label="Save" disabled={!value.title.trim()}><Check size={16} /></button>
            <button type="button" title="Cancel" aria-label="Cancel card edit" onClick={onCancel}><X size={16} /></button>
        </div>
    </form>;
}

export function KanbanKit(props) {
    const { id, data, preset = 'Trello', viewOnly, allowInlineEdit = true, allowAddCard = true,
        allowColumnDrag = true, allowColumnAdder = true, virtualization = true, pageSize = 20, height = '650px', style } = props;
    const [board, setBoard] = useState(() => normalizeBoard(data));
    const current = useRef(board);
    const previousData = useRef(data);
    const [editing, setEditing] = useState(null);
    const [adding, setAdding] = useState(null);
    const [addingColumn, setAddingColumn] = useState(false);
    const [error, setError] = useState(null);
    const pending = useRef(new Map());
    const blocked = useRef(new Set());
    const custom = useRef({});
    const compiled = useRef({ source: null, factory: null });
    const readOnly = () => Boolean(viewOnly || custom.current.viewOnly);
    const clearRequests = () => {
        pending.current.forEach(request => clearTimeout(request.timer));
        pending.current.clear();
        blocked.current.clear();
    };
    useEffect(() => {
        if (previousData.current === data) return;
        previousData.current = data;
        const next = normalizeBoard(data);
        current.current = next;
        setBoard(next);
        setEditing(null);
        setAdding(null);
        setAddingColumn(false);
        setError(null);
        clearRequests();
    }, [data]);
    useEffect(() => () => clearRequests(), []);

    const report = async (handler, payload) => {
        if (typeof handler !== 'function') return;
        try {
            const result = await handler(JSON.stringify({ componentId: id, ...payload }));
            if (result?.error) throw new Error(result.error.message || result.error);
        }
        catch (failure) { setError(failure.message || 'The server request failed.'); }
    };
    const commit = (next, action, details) => {
        current.current = next;
        setBoard(next);
        if (props.setState) props.setState({ board: next });
        report(props.onChange, { action, ...details, data: next });
    };
    const saveTitle = (itemId, title) => {
        if (readOnly() || !allowInlineEdit) return;
        const previousTitle = current.current[itemId].title;
        commit({ ...current.current, [itemId]: { ...current.current[itemId], title } },
            'edit', { itemId, title, previousTitle });
        setEditing(null);
    };
    const saveCard = (itemId, value) => {
        if (readOnly() || !allowInlineEdit) return;
        const card = current.current[itemId];
        const content = { ...card.content,
            description: value.description.trim(), priority: value.priority,
            assignee: value.assignee.trim(), dueDate: value.dueDate, category: value.category.trim() };
        const title = value.title.trim();
        commit({ ...current.current, [itemId]: { ...card, title, content } },
            'edit', { itemId, title, content, previousTitle: card.title });
        setEditing(null);
    };
    const addCard = (columnId, value, position = 'bottom') => {
        if (readOnly() || !allowAddCard) return;
        const title = typeof value === 'string' ? value.trim() : value.title.trim();
        if (!title) return;
        const cardId = `card-${newId()}`;
        const content = typeof value === 'string' ? undefined : {
            description: value.description.trim(), priority: value.priority,
            assignee: value.assignee.trim(), dueDate: value.dueDate, category: value.category.trim()
        };
        const card = { id: cardId, title, parentId: columnId, children: [], totalChildrenCount: 0, type: 'card', ...(content ? { content } : {}) };
        const column = current.current[columnId];
        commit({ ...current.current, [cardId]: card, [columnId]: { ...adjustCount(column, 1),
            ...(column.totalItems === undefined ? {} : { totalItems: column.totalItems + 1 }),
            children: position === 'top' ? [cardId, ...column.children] : [...column.children, cardId] } },
        'addCard', { card, columnId, position });
        setAdding(null);
    };
    const addColumn = title => {
        if (readOnly() || !allowColumnAdder || !title.trim()) return;
        const columnId = `column-${newId()}`;
        const column = { id: columnId, title: title.trim(), parentId: 'root', children: [], totalChildrenCount: 0 };
        const root = current.current.root;
        commit({ ...current.current, root: { ...adjustCount(root, 1), children: [...root.children, columnId] }, [columnId]: column },
            'addColumn', { column });
        setAddingColumn(false);
    };
    const toggleColumn = columnId => {
        if (readOnly()) return;
        const column = current.current[columnId];
        commit({ ...current.current, [columnId]: { ...column, content: { ...column.content, collapsed: !collapsed(column) } } },
            'toggleColumn', { columnId, collapsed: !collapsed(column) });
    };
    const failLoad = (columnId, message) => {
        const request = pending.current.get(columnId);
        if (request) clearTimeout(request.timer);
        pending.current.delete(columnId);
        blocked.current.add(columnId);
        setError(message);
    };
    const loadMore = columnId => {
        if ((typeof props.onLoadMore !== 'function' && typeof custom.current.loadMore !== 'function') || pending.current.has(columnId) || blocked.current.has(columnId)) return;
        const column = current.current[columnId];
        if (!column || column.children.length >= column.totalChildrenCount) return;
        const requestId = newId();
        const timer = setTimeout(() => failLoad(columnId, 'Loading cards timed out. Retry to continue.'), 30000);
        pending.current.set(columnId, { requestId, timer });
        const request = { componentId: id, requestId, columnId, offset: column.children.length, pageSize, loadedIds: column.children };
        Promise.resolve().then(() => custom.current.loadMore
            ? custom.current.loadMore(columnId, request) : props.onLoadMore(JSON.stringify(request)))
            .then(result => {
                if (pending.current.get(columnId)?.requestId !== requestId) return;
                if (custom.current.loadMore && result && (Array.isArray(result) || result.cards)) {
                    acceptPage({ ...request, ...(Array.isArray(result) ? { cards: result } : result) });
                } else if (result?.error) failLoad(columnId, result.error.message || result.error);
            })
            .catch(failure => {
                if (pending.current.get(columnId)?.requestId === requestId) failLoad(columnId, failure.message || 'Loading cards failed.');
            });
    };
    const acceptPage = result => {
        if (!result || pending.current.get(result.columnId)?.requestId !== result.requestId) return;
        if (result.error) { failLoad(result.columnId, result.error); return; }
        const column = current.current[result.columnId];
        const next = { ...current.current };
        const children = [...column.children];
        (Array.isArray(result.cards) ? result.cards : result.cards ? [result.cards] : []).forEach(card => {
            if (!card.id || next[card.id]) return;
            next[card.id] = { ...card, parentId: column.id, type: card.type || 'card', children: [], totalChildrenCount: 0 };
            children.push(card.id);
        });
        const total = result.totalChildrenCount ?? column.totalChildrenCount;
        if (children.length === column.children.length && total > children.length) {
            failLoad(column.id, 'No new cards were returned. Retry or check the data provider.');
            return;
        }
        clearTimeout(pending.current.get(column.id).timer);
        pending.current.delete(column.id);
        next[column.id] = { ...column, children, totalChildrenCount: Math.max(children.length, total) };
        current.current = next;
        setBoard(next);
        if (props.setState) props.setState({ board: next });
    };
    useEffect(() => { acceptPage(props.loadResult); }, [props.loadResult]);

    const renderCard = ({ data: card }) => <article className="ukk-card" style={{ borderLeftColor: card.content?.categoryColor }}>
        {card.content?.coverImage && <img className="ukk-cover" src={card.content.coverImage} alt={card.content.coverAlt || 'Card cover'} draggable={false} />}
        {card.content?.labels?.length > 0 && <div className="ukk-labels">{card.content.labels.map(label =>
            <span key={typeof label === 'string' ? label : label.text || label.name} style={{ backgroundColor: label.color }}>
                {typeof label === 'string' ? label : label.text || label.name}</span>)}</div>}
        {editing === card.id ? <CardEditor key={card.id} card={card}
            onSave={value => saveCard(card.id, value)} onCancel={() => setEditing(null)} /> :
            <div className="ukk-title-row"><span className="ukk-card-title">{card.title}</span>
                {!readOnly() && allowInlineEdit && <button type="button" className="ukk-edit" title="Edit card" aria-label={`Edit ${card.title}`}
                    draggable={false} onPointerDown={event => event.stopPropagation()}
                    onClick={event => { event.stopPropagation(); setEditing(card.id); }}><Pencil size={14} /></button>}</div>}
        {card.content?.description && <p className="ukk-description">{card.content.description}</p>}
        <div className="ukk-meta">
            {preset === 'ClickUp' && <User size={14} aria-label="Assignee" />}
            {card.content?.priority && <span className={`ukk-priority ukk-priority-${String(card.content.priority).toLowerCase()}`}><Flag size={12} />{card.content.priority}</span>}
            {card.content?.dueDate && <time><Calendar size={12} /> {card.content.dueDate}</time>}
            {card.content?.category && <span className="ukk-category" style={{ color: card.content.categoryColor }}>{card.content.category}</span>}
            {card.content?.assignee && <span className="ukk-assignee" style={{ backgroundColor: card.content.avatarColor }} title={card.content.assignee}>{card.content.assignee}</span>}
        </div>
        {card.content?.members?.length > 0 && <div className="ukk-members">{card.content.members.slice(0, 4).map(member =>
            <span key={member} title={member}>{member.split(' ').map(part => part[0]).join('')}</span>)}
            {card.content.members.length > 4 && <span title={card.content.members.slice(4).join(', ')}>+{card.content.members.length - 4}</span>}
        </div>}
    </article>;
    const renderColumnHeader = column => <div className="ukk-heading-wrap">
        <div className="ukk-column-heading" style={{ borderColor: column.content?.color }}>
            {editing === column.id ? <InlineTitle key={column.id} title={column.title} label="Column title"
                onSave={title => saveTitle(column.id, title)} onCancel={() => setEditing(null)} /> : <>
                <span className="ukk-status" style={{ backgroundColor: column.content?.color }} />
                <span className="ukk-column-title">{column.title}</span><span className="ukk-count">{preset === 'InfiniteScroll' ? `${column.children.length}/` : ''}{column.totalItemsCount ?? column.totalChildrenCount}</span>
                {!readOnly() && <button type="button" title={collapsed(column) ? 'Expand column' : 'Collapse column'} aria-label={`${collapsed(column) ? 'Expand' : 'Collapse'} ${column.title}`}
                    onPointerDown={event => event.stopPropagation()} onClick={event => { event.stopPropagation(); toggleColumn(column.id); }}>
                    {collapsed(column) ? <ChevronRight size={14} /> : <ChevronLeft size={14} />}</button>}
                {!readOnly() && !collapsed(column) && allowAddCard && <button type="button" title="Add card at top" aria-label={`Add card at top of ${column.title}`}
                    onPointerDown={event => event.stopPropagation()} onClick={event => { event.stopPropagation(); setAdding({ columnId: column.id, position: 'top' }); }}><Plus size={14} /></button>}
                {!readOnly() && !collapsed(column) && allowInlineEdit && <button type="button" title="Edit column" aria-label={`Edit ${column.title}`}
                    onPointerDown={event => event.stopPropagation()} onClick={event => { event.stopPropagation(); setEditing(column.id); }}><Pencil size={14} /></button>}</>}
        </div>
        {adding?.columnId === column.id && adding.position === 'top' && <CardEditor key={`top-${column.id}`}
            card={{ title: '' }} onSave={value => addCard(column.id, value, 'top')} onCancel={() => setAdding(null)} />}
    </div>;
    const renderListFooter = column => adding?.columnId === column.id && adding.position === 'bottom'
        ? <CardEditor key={`bottom-${column.id}`} card={{ title: '' }}
            onSave={value => addCard(column.id, value, 'bottom')} onCancel={() => setAdding(null)} />
        : <button type="button" className="ukk-add" onClick={event => { event.stopPropagation(); setAdding({ columnId: column.id, position: 'bottom' }); }}><Plus size={16} /> {preset === 'ClickUp' ? 'Add task' : 'Add card'}</button>;
    const renderColumnAdder = () => <div className="ukk-column-adder">{addingColumn
        ? <InlineTitle label="New column title" onSave={addColumn} onCancel={() => setAddingColumn(false)} />
        : <button type="button" className="ukk-add" onClick={() => setAddingColumn(true)}><Plus size={16} /> Add column</button>}</div>;
    const defaults = { renderCard, renderColumnHeader, renderListFooter, renderColumnAdder };
    const api = { getData: () => current.current, setData: next => {
        clearRequests(); const normalized = normalizeBoard(next); current.current = normalized; setBoard(normalized);
        if (props.setState) props.setState({ board: normalized });
    }, addCard, addColumn, editItem: saveTitle, toggleColumn, loadMore, dropHandler, dropColumnHandler };
    let customizationError;
    try {
        if (compiled.current.source !== (props.clientScript || '')) {
            compiled.current = { source: props.clientScript || '', factory: props.clientScript
                ? new Function('React', 'render', 'defaults', 'api', `"use strict";\n${props.clientScript}`) : null };
        }
        const clientOptions = compiled.current.factory?.(React, props.render, defaults, api) || {};
        custom.current = { ...(props.options || {}), ...clientOptions };
    } catch (failure) { customizationError = `ClientScript: ${failure.message}`; custom.current = props.options || {}; }
    const options = custom.current;
    const emit = (name, payload, args = []) => {
        try { options[name]?.(...args); } catch (failure) { setError(failure.message); }
        report(props[name], payload);
    };
    const configMap = { card: { render: renderCard, isDraggable: !readOnly() && !editing }, ...(options.configMap || {}) };
    Object.keys(configMap).forEach(type => {
        const config = configMap[type];
        configMap[type] = { ...config, isDraggable: !readOnly() && !editing && config.isDraggable !== false,
            render: typeof config.render === 'function' ? config.render : config.component
                ? cardProps => props.render?.(cardProps.data.content?.component || config.component) : renderCard };
    });
    Object.values(board).forEach(item => {
        if (item.type && !configMap[item.type]) configMap[item.type] = configMap.card;
    });
    const libraryProps = Object.fromEntries(libraryOptionNames.filter(name => options[name] !== undefined).map(name => [name, options[name]]));
    for (const name of ['columnStyle', 'columnListContentStyle', 'cardWrapperStyle']) {
        if (libraryProps[name] && typeof libraryProps[name] !== 'function') {
            const value = libraryProps[name]; libraryProps[name] = () => value;
        }
    }
    for (const name of ['columnListContentClassName', 'columnClassName']) {
        if (libraryProps[name] && typeof libraryProps[name] !== 'function') {
            const value = libraryProps[name]; libraryProps[name] = () => value;
        }
    }
    if (options.allowListFooter !== undefined && typeof options.allowListFooter !== 'function') libraryProps.allowListFooter = () => options.allowListFooter;
    return <section id={id} className={`ukk ukk-${preset.toLowerCase()}`} style={{ height, ...style }} aria-label="Kanban board">
        {(error || customizationError) && <div className="ukk-error" role="alert"><span>{customizationError || error}</span>
            <button type="button" title="Retry" aria-label="Retry" onClick={() => {
                const columns = [...blocked.current]; blocked.current.clear(); setError(null); columns.forEach(loadMore);
            }}><RotateCw size={16} /></button>
            <button type="button" title="Dismiss" aria-label="Dismiss" onClick={() => setError(null)}><X size={16} /></button>
        </div>
        }
        <Kanban renderListFooter={renderListFooter} renderColumnAdder={renderColumnAdder}
            cardsGap={props.cardsGap ?? 10} {...libraryProps}
            dataSource={board} configMap={configMap} viewOnly={Boolean(viewOnly || options.viewOnly)} virtualization={options.virtualization ?? virtualization}
            allowListFooter={column => !readOnly() && allowAddCard && (options.allowListFooter === undefined || resolve(options.allowListFooter, column))}
            allowColumnAdder={!readOnly() && allowColumnAdder && options.allowColumnAdder !== false}
            allowColumnDrag={!readOnly() && allowColumnDrag && !editing && options.allowColumnDrag !== false}
            rootClassName={`ukk-board ${options.rootClassName || ''}`} rootStyle={{ height: '100%', minHeight: 0, ...options.rootStyle }}
            columnWrapperStyle={column => ({ width: collapsed(column) ? 58 : 300, minWidth: collapsed(column) ? 58 : 240,
                maxWidth: 'calc(100vw - 48px)', height: '100%', flexShrink: 0, ...resolve(options.columnWrapperStyle, column) })}
            columnWrapperClassName={column => `${collapsed(column) ? 'ukk-collapsed' : ''} ${resolve(options.columnWrapperClassName, column) || ''}`}
            renderColumnHeader={column => <div className={resolve(options.columnHeaderClassName, column)} style={resolve(options.columnHeaderStyle, column)}>
                {(options.renderColumnHeader || renderColumnHeader)(column)}</div>}
            renderSkeletonCard={({ column, index }) => <SkeletonCard column={column} index={index} loadMore={loadMore} renderContent={options.renderSkeletonCard} />}
            loadMore={loadMore}
            onCardMove={move => {
                if (readOnly()) return;
                const source = current.current;
                const isolated = { ...source,
                    [move.fromColumnId]: { ...source[move.fromColumnId] },
                    [move.toColumnId]: { ...source[move.toColumnId] } };
                const next = dropHandler(move, isolated, (column, card) => ({ ...card, parentId: column.id }),
                    column => adjustCount(column, 1), column => adjustCount(column, -1));
                commit(next, 'moveCard', { move });
                emit('onCardMove', { move, data: next }, [move]);
            }}
            onColumnMove={move => {
                if (readOnly()) return;
                const next = dropColumnHandler(move, { ...current.current, root: { ...current.current.root } });
                commit(next, 'moveColumn', { move });
                emit('onColumnMove', { move, data: next }, [move]);
            }}
            onCardClick={(event, card) => emit('onCardClick', { card }, [event, card])}
            onColumnClick={(event, column) => emit('onColumnClick', { column }, [event, column])}
            onScroll={(event, column) => emit('onScroll', { column, scrollTop: event.target.scrollTop,
                scrollHeight: event.target.scrollHeight, clientHeight: event.target.clientHeight }, [event, column])}
            onCardDndStateChange={info => emit('onCardDndStateChange', { state: eventState(info.state), card: info.card, column: info.column }, [info])}
            onColumnDndStateChange={info => emit('onColumnDndStateChange', { state: eventState(info.state), card: info.card, column: info.column }, [info])}
        />
    </section>;
}

class KanbanErrorBoundary extends React.Component {
    state = { error: null };
    static getDerivedStateFromError(error) { return { error }; }
    componentDidUpdate(previous) {
        if (this.state.error && (previous.data !== this.props.data || previous.clientScript !== this.props.clientScript)) {
            this.setState({ error: null });
        }
    }
    render() {
        return this.state.error
            ? <section id={this.props.id} className="ukk" style={{ height: this.props.height || '260px' }}>
                <div className="ukk-error" role="alert">Kanban: {this.state.error.message}</div>
            </section> : this.props.children;
    }
}

export default withComponentFeatures(props => <KanbanErrorBoundary data={props.data} clientScript={props.clientScript} id={props.id} height={props.height}>
    <KanbanKit {...props} />
</KanbanErrorBoundary>);


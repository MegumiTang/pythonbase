import { useEffect, useState } from 'react'
import { createRoot } from 'react-dom/client'
import './style.css'

function App() {
  const [status, setStatus] = useState('checking')

  async function checkAPI() {
    setStatus('checking')
    try {
      const res = await fetch('/api/health', { signal: AbortSignal.timeout(5000) })
      const data = await res.json()
      setStatus(res.ok && data.status === 'ok' ? 'ready' : 'error')
    } catch {
      setStatus('error')
    }
  }

  useEffect(() => { checkAPI() }, [])

  const labels = {
    checking: '正在检查连接…',
    ready: '已连接',
    error: '连接失败',
  }

  return (
    <main>
      <header>
        <svg width="36" height="36" viewBox="0 0 34 34" aria-hidden="true">
          <rect width="34" height="34" rx="10" fill="#3452cc" />
          <path d="M8 11h17M8 17h11M8 23h7" stroke="white" strokeWidth="3" strokeLinecap="round" />
          <circle cx="24" cy="22" r="3.4" fill="#87f2cb" />
        </svg>
        <h1>数字员工管理台</h1>
      </header>
      <section>
        <h2>本地开发环境</h2>
        <dl aria-live="polite">
          <div><dt>React 前端</dt><dd className="ready">已启动</dd></div>
          <div><dt>FastAPI 后端</dt><dd className={status}>{labels[status]}</dd></div>
        </dl>
        {status === 'error' && (
          <p>请在项目根目录使用 HZXZ 环境启动后端，再检查连接。<code>conda run -n HZXZ python -m uvicorn backend.main:app --reload --reload-dir backend</code></p>
        )}
        <footer>
          <button onClick={checkAPI} disabled={status === 'checking'}>重新检查</button>
          <a href="http://127.0.0.1:8000/docs" target="_blank" rel="noreferrer">打开接口文档 ↗</a>
        </footer>
      </section>
    </main>
  )
}

createRoot(document.getElementById('root')).render(<App />)

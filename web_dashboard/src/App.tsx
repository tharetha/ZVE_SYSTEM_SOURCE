import React, { useState, useEffect } from 'react';
import { 
  Shield, 
  Activity, 
  MapPin, 
  Coins, 
  Settings as SettingsIcon, 
  LogOut, 
  CheckCircle, 
  AlertTriangle, 
  FileText,
  UserCheck
} from 'lucide-react';
import Dashboard from './pages/Dashboard';
import Operations from './pages/Operations';
import Finance from './pages/Finance';
import Settings from './pages/Settings';
import liveTelemetry from './services/websocket';

function App() {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [activeTab, setActiveTab] = useState<'dashboard' | 'operations' | 'finance' | 'settings'>('dashboard');
  const [alertMessage, setAlertMessage] = useState<string | null>(null);
  const [alertHistory, setAlertHistory] = useState<string[]>([]);
  const [systemHealth, setSystemHealth] = useState({
    db: 'connected',
    grpc: 'connected',
    worm: 'verified'
  });

  // Check login on startup
  useEffect(() => {
    const token = localStorage.getItem('zve_admin_token');
    const savedUser = localStorage.getItem('zve_admin_user');
    if (token && savedUser) {
      setIsAuthenticated(true);
      setUsername(savedUser);
    }
  }, []);

  // Set up WebSocket alert listener
  useEffect(() => {
    if (isAuthenticated) {
      liveTelemetry.connect();
      const unsubscribe = liveTelemetry.subscribeAlerts((msg) => {
        setAlertMessage(msg);
        setAlertHistory(prev => [msg, ...prev.slice(0, 19)]);
        
        // Auto-dismiss alert after 6 seconds
        setTimeout(() => {
          setAlertMessage(curr => curr === msg ? null : curr);
        }, 6000);

        // If officer was suspended, simulate backend state change
        if (msg.includes("suspended")) {
          setSystemHealth(prev => ({ ...prev, db: 'warning' }));
          setTimeout(() => setSystemHealth(prev => ({ ...prev, db: 'connected' })), 4000);
        }
      });
      return () => {
        unsubscribe();
        liveTelemetry.disconnect();
      };
    }
  }, [isAuthenticated]);

  const handleLogin = (e: React.FormEvent) => {
    e.preventDefault();
    if (username.toUpperCase() === 'ADMIN' && password === 'admin123') {
      localStorage.setItem('zve_admin_token', 'mock-jwt-admin-token-zve');
      localStorage.setItem('zve_admin_user', username);
      setIsAuthenticated(true);
    } else {
      alert("Invalid credentials! Try ADMIN / admin123");
    }
  };

  const handleLogout = () => {
    localStorage.removeItem('zve_admin_token');
    localStorage.removeItem('zve_admin_user');
    setIsAuthenticated(false);
    liveTelemetry.disconnect();
  };

  if (!isAuthenticated) {
    return (
      <div className="min-h-screen bg-background flex flex-col items-center justify-center p-4">
        {/* Decorative background glow */}
        <div className="absolute w-[500px] h-[500px] bg-sky-500/10 rounded-full blur-[120px] top-1/4 left-1/4 -z-10 animate-pulse-slow"></div>
        <div className="absolute w-[400px] h-[400px] bg-emerald-500/5 rounded-full blur-[100px] bottom-1/4 right-1/4 -z-10"></div>
        
        <div className="w-full max-w-md glass-panel rounded-2xl p-8 shadow-2xl border border-cardBorder/60 animate-slide-up">
          <div className="flex flex-col items-center mb-8">
            <div className="p-4 bg-sky-500/10 rounded-2xl border border-sky-500/30 mb-4">
              <Shield className="w-12 h-12 text-primary-500" />
            </div>
            <h1 className="text-3xl font-extrabold tracking-tight text-white">ZVE SYSTEM</h1>
            <p className="text-sm text-slate-400 mt-1 uppercase tracking-wider text-center">
              Zambia Verify & Enforce Dashboard
            </p>
          </div>

          <form onSubmit={handleLogin} className="space-y-6">
            <div>
              <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400 mb-2">
                Administrator Username
              </label>
              <input 
                type="text" 
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                placeholder="Enter ADMIN" 
                className="w-full bg-[#0E1424] border border-cardBorder rounded-xl px-4 py-3 text-white placeholder-slate-500 focus:outline-none focus:border-primary-500 transition-colors"
                required
              />
            </div>
            
            <div>
              <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400 mb-2">
                Password
              </label>
              <input 
                type="password" 
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Enter admin123" 
                className="w-full bg-[#0E1424] border border-cardBorder rounded-xl px-4 py-3 text-white placeholder-slate-500 focus:outline-none focus:border-primary-500 transition-colors"
                required
              />
            </div>

            <button 
              type="submit" 
              className="w-full bg-gradient-to-r from-primary-600 to-primary-500 hover:from-primary-500 hover:to-primary-600 text-white font-bold py-3.5 rounded-xl transition-all shadow-lg shadow-primary-500/20 active:scale-[0.98]"
            >
              Secure System Authentication
            </button>
          </form>

          <div className="mt-8 text-center text-xs text-slate-500 border-t border-cardBorder/40 pt-4">
            Authorized Personnel Only • ZDPA Act No. 3 of 2021 Compliant
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-background text-slate-100 flex overflow-hidden">
      
      {/* 1. Sidebar Navigation */}
      <aside className="w-72 bg-[#0C1222] border-r border-cardBorder/80 flex flex-col justify-between shrink-0">
        <div>
          {/* Brand Header */}
          <div className="p-6 border-b border-cardBorder/40 flex items-center gap-3">
            <div className="p-2 bg-sky-500/10 rounded-xl border border-sky-500/20">
              <Shield className="w-7 h-7 text-primary-500" />
            </div>
            <div>
              <h2 className="text-xl font-bold tracking-tight text-white leading-none">ZVE System</h2>
              <span className="text-[10px] text-slate-400 uppercase tracking-widest font-semibold mt-1 block">Government Admin</span>
            </div>
          </div>

          {/* Navigation Links */}
          <nav className="p-4 space-y-1">
            <button 
              onClick={() => setActiveTab('dashboard')}
              className={`w-full flex items-center gap-3.5 px-4 py-3.5 rounded-xl text-sm font-semibold transition-all ${
                activeTab === 'dashboard' 
                  ? 'bg-primary-500/10 border border-primary-500/20 text-white' 
                  : 'text-slate-400 hover:text-white hover:bg-cardBg/30 border border-transparent'
              }`}
            >
              <Activity className="w-5 h-5" />
              Overview Dashboard
            </button>

            <button 
              onClick={() => setActiveTab('operations')}
              className={`w-full flex items-center gap-3.5 px-4 py-3.5 rounded-xl text-sm font-semibold transition-all ${
                activeTab === 'operations' 
                  ? 'bg-primary-500/10 border border-primary-500/20 text-white' 
                  : 'text-slate-400 hover:text-white hover:bg-cardBg/30 border border-transparent'
              }`}
            >
              <MapPin className="w-5 h-5" />
              Live Operations
            </button>

            <button 
              onClick={() => setActiveTab('finance')}
              className={`w-full flex items-center gap-3.5 px-4 py-3.5 rounded-xl text-sm font-semibold transition-all ${
                activeTab === 'finance' 
                  ? 'bg-primary-500/10 border border-primary-500/20 text-white' 
                  : 'text-slate-400 hover:text-white hover:bg-cardBg/30 border border-transparent'
              }`}
            >
              <Coins className="w-5 h-5" />
              Tariff & Finance
            </button>

            <button 
              onClick={() => setActiveTab('settings')}
              className={`w-full flex items-center gap-3.5 px-4 py-3.5 rounded-xl text-sm font-semibold transition-all ${
                activeTab === 'settings' 
                  ? 'bg-primary-500/10 border border-primary-500/20 text-white' 
                  : 'text-slate-400 hover:text-white hover:bg-cardBg/30 border border-transparent'
              }`}
            >
              <SettingsIcon className="w-5 h-5" />
              Settings & Handover
            </button>
          </nav>
        </div>

        {/* User profile bottom card */}
        <div className="p-4 border-t border-cardBorder/40">
          <div className="glass-panel p-4 rounded-xl border border-cardBorder/60 flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-primary-500/10 border border-primary-500/20 flex items-center justify-center font-bold text-primary-500 text-sm">
                SZ
              </div>
              <div className="overflow-hidden">
                <p className="text-xs font-semibold text-white truncate">Smart Zambia Institute</p>
                <p className="text-[10px] text-slate-400 truncate">Role: Super Admin</p>
              </div>
            </div>
            <button 
              onClick={handleLogout}
              title="Logout"
              className="text-slate-400 hover:text-accent-rose p-1.5 rounded-lg hover:bg-accent-rose/5 transition-colors"
            >
              <LogOut className="w-4 h-4" />
            </button>
          </div>
        </div>
      </aside>

      {/* 2. Main Content Area */}
      <main className="flex-1 flex flex-col min-w-0 overflow-y-auto relative">
        
        {/* Global Notifications Alert Toast */}
        {alertMessage && (
          <div className="absolute top-4 right-4 z-50 glass-panel border border-accent-amber/40 shadow-2xl rounded-xl p-4 w-96 animate-slide-up flex gap-3">
            <AlertTriangle className="w-5 h-5 text-accent-amber shrink-0 mt-0.5" />
            <div>
              <h4 className="text-xs font-bold text-accent-amber uppercase tracking-wider">Live System Event</h4>
              <p className="text-xs text-slate-200 mt-1 leading-relaxed">{alertMessage}</p>
            </div>
          </div>
        )}

        {/* Top Header Controls & Health Status */}
        <header className="h-20 border-b border-cardBorder/40 px-8 flex items-center justify-between shrink-0">
          <div>
            <h1 className="text-2xl font-bold tracking-tight text-white uppercase">
              {activeTab === 'dashboard' && 'Zambia Identity Dashboard'}
              {activeTab === 'operations' && 'Live Traffic Operations Map'}
              {activeTab === 'finance' && 'Tariff & Fine Management'}
              {activeTab === 'settings' && 'System Configuration'}
            </h1>
            <p className="text-xs text-slate-400">
              Smart Zambia Institute & RTSA Secure Gateway
            </p>
          </div>

          {/* System Status Indicators */}
          <div className="flex items-center gap-6">
            {/* Database indicator */}
            <div className="flex items-center gap-2">
              <span className={`w-2.5 h-2.5 rounded-full ${
                systemHealth.db === 'connected' ? 'bg-accent-emerald animate-pulse' : 'bg-accent-amber animate-ping'
              }`}></span>
              <span className="text-xs font-semibold text-slate-300">
                DB: {systemHealth.db === 'connected' ? 'PostgreSQL' : 'In-Memory Fallback'}
              </span>
            </div>

            {/* AI gRPC service indicator */}
            <div className="flex items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-accent-emerald animate-pulse"></span>
              <span className="text-xs font-semibold text-slate-300">gRPC AI: Active</span>
            </div>

            {/* WORM integrity indicator */}
            <div className="flex items-center gap-2">
              <CheckCircle className="w-4 h-4 text-accent-emerald" />
              <span className="text-xs font-semibold text-slate-300">WORM Audit: Verified</span>
            </div>
          </div>
        </header>

        {/* Tab Page Router */}
        <div className="p-8 flex-1">
          {activeTab === 'dashboard' && <Dashboard />}
          {activeTab === 'operations' && <Operations />}
          {activeTab === 'finance' && <Finance />}
          {activeTab === 'settings' && <Settings alerts={alertHistory} />}
        </div>
      </main>
    </div>
  );
}

export default App;

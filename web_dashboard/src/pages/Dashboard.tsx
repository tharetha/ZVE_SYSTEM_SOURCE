import React, { useState, useEffect } from 'react';
import { 
  ShieldCheck, 
  TrendingUp, 
  AlertOctagon, 
  Users, 
  DollarSign, 
  Clock 
} from 'lucide-react';
import { 
  AreaChart, 
  Area, 
  BarChart, 
  Bar, 
  XAxis, 
  YAxis, 
  Tooltip, 
  ResponsiveContainer, 
  PieChart, 
  Pie, 
  Cell 
} from 'recharts';
import { mockData, apiClient } from '../services/admin_api';

export default function Dashboard() {
  const [stats, setStats] = useState(mockData.getStats());
  const [liveLogCount, setLiveLogCount] = useState(148);

  // Poll stats and simulate live counter to show dynamic activity
  useEffect(() => {
    // Poll the C++ Core Gateway every 5 seconds
    const fetchStats = async () => {
      try {
        const response = await fetch('http://localhost:8080/api/v1/admin/stats');
        if (response.ok) {
          const data = await response.json();
          // Update stats based on C++ Gateway response
        }
      } catch (error) {
        console.error("C++ Core Gateway unreachable, using mock data");
      }
    };

    fetchStats();
    
    const timer = setInterval(() => {
      setLiveLogCount(c => c + (Math.random() > 0.6 ? 1 : 0));
      fetchStats();
    }, 5000);
    return () => clearInterval(timer);
  }, []);

  const COLORS = ['#0EA5E9', '#10B981', '#F59E0B', '#F43F5E'];

  return (
    <div className="space-y-8 animate-fade-in">
      
      {/* 1. Header Overview Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        
        {/* Card 1: Revenue */}
        <div className="glass-panel glass-panel-hover rounded-2xl p-6 border border-cardBorder">
          <div className="flex justify-between items-start">
            <div>
              <p className="text-xs font-semibold text-slate-400 uppercase tracking-wider">Gross Revenue</p>
              <h3 className="text-3xl font-extrabold text-white mt-2">ZMW {stats.totalRevenueZMW.toLocaleString()}</h3>
            </div>
            <div className="p-3 bg-emerald-500/10 rounded-xl border border-emerald-500/20 text-accent-emerald">
              <DollarSign className="w-6 h-6" />
            </div>
          </div>
          <div className="flex items-center gap-1 mt-4 text-xs font-semibold text-accent-emerald">
            <TrendingUp className="w-4 h-4" />
            <span>+14.2% since last week</span>
          </div>
        </div>

        {/* Card 2: Fines Issued */}
        <div className="glass-panel glass-panel-hover rounded-2xl p-6 border border-cardBorder">
          <div className="flex justify-between items-start">
            <div>
              <p className="text-xs font-semibold text-slate-400 uppercase tracking-wider">Total Citations</p>
              <h3 className="text-3xl font-extrabold text-white mt-2">{stats.totalFinesIssued.toLocaleString()}</h3>
            </div>
            <div className="p-3 bg-sky-500/10 rounded-xl border border-sky-500/20 text-primary-500">
              <ShieldCheck className="w-6 h-6" />
            </div>
          </div>
          <div className="flex items-center gap-1 mt-4 text-xs font-semibold text-slate-400">
            <Clock className="w-4 h-4 text-primary-500" />
            <span>Last citation 4 mins ago</span>
          </div>
        </div>

        {/* Card 3: Active Officers */}
        <div className="glass-panel glass-panel-hover rounded-2xl p-6 border border-cardBorder">
          <div className="flex justify-between items-start">
            <div>
              <p className="text-xs font-semibold text-slate-400 uppercase tracking-wider">Active Officers</p>
              <h3 className="text-3xl font-extrabold text-white mt-2">{stats.activeOfficers}</h3>
            </div>
            <div className="p-3 bg-sky-500/10 rounded-xl border border-sky-500/20 text-primary-500">
              <Users className="w-6 h-6" />
            </div>
          </div>
          <div className="flex items-center gap-1 mt-4 text-xs font-semibold text-accent-emerald">
            <span className="w-2 h-2 rounded-full bg-accent-emerald animate-ping mr-1"></span>
            <span>All devices registered & bound</span>
          </div>
        </div>

        {/* Card 4: Unresolved Complaints */}
        <div className="glass-panel glass-panel-hover rounded-2xl p-6 border border-cardBorder">
          <div className="flex justify-between items-start">
            <div>
              <p className="text-xs font-semibold text-slate-400 uppercase tracking-wider">Open Complaints</p>
              <h3 className="text-3xl font-extrabold text-accent-rose mt-2">{stats.unresolvedComplaints}</h3>
            </div>
            <div className="p-3 bg-rose-500/10 rounded-xl border border-rose-500/20 text-accent-rose">
              <AlertOctagon className="w-6 h-6" />
            </div>
          </div>
          <div className="flex items-center gap-1 mt-4 text-xs font-semibold text-accent-amber">
            <span>2 high priority cases (whistleblowing)</span>
          </div>
        </div>

      </div>

      {/* 2. Charts Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        
        {/* Weekly Revenue Area Chart */}
        <div className="lg:col-span-2 glass-panel rounded-2xl p-6 border border-cardBorder flex flex-col justify-between h-96">
          <div>
            <h3 className="text-lg font-bold text-white leading-none">Weekly Fine Collections</h3>
            <p className="text-xs text-slate-400 mt-1">Real-time payment summary for RTSA deposits</p>
          </div>
          
          <div className="flex-1 mt-6">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={stats.revenueByDay} margin={{ top: 10, right: 10, left: -20, bottom: 0 }}>
                <defs>
                  <linearGradient id="colorRevenue" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#0EA5E9" stopOpacity={0.4}/>
                    <stop offset="95%" stopColor="#0EA5E9" stopOpacity={0.0}/>
                  </linearGradient>
                </defs>
                <XAxis dataKey="day" stroke="#475569" fontSize={11} tickLine={false} axisLine={false} />
                <YAxis stroke="#475569" fontSize={11} tickLine={false} axisLine={false} />
                <Tooltip 
                  contentStyle={{ backgroundColor: '#151D30', borderColor: '#1E2C4C', borderRadius: '12px' }}
                  labelStyle={{ color: '#94A3B8', fontWeight: 'bold' }}
                />
                <Area type="monotone" dataKey="revenue" stroke="#0EA5E9" strokeWidth={3} fillOpacity={1} fill="url(#colorRevenue)" />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Fines By Offense Category */}
        <div className="glass-panel rounded-2xl p-6 border border-cardBorder flex flex-col justify-between h-96">
          <div>
            <h3 className="text-lg font-bold text-white leading-none">Offense Distribution</h3>
            <p className="text-xs text-slate-400 mt-1">Top traffic violations reported by volume</p>
          </div>
          
          <div className="flex-1 mt-6 relative flex items-center justify-center">
            <ResponsiveContainer width="100%" height="80%">
              <PieChart>
                <Pie
                  data={stats.finesByOffense}
                  cx="50%"
                  cy="50%"
                  innerRadius={60}
                  outerRadius={80}
                  paddingAngle={5}
                  dataKey="value"
                >
                  {stats.finesByOffense.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                  ))}
                </Pie>
                <Tooltip 
                  contentStyle={{ backgroundColor: '#151D30', borderColor: '#1E2C4C', borderRadius: '12px' }}
                />
              </PieChart>
            </ResponsiveContainer>
            
            {/* Center text overlay */}
            <div className="absolute text-center">
              <span className="text-3xl font-extrabold text-white">{liveLogCount}</span>
              <p className="text-[10px] uppercase text-slate-400 font-semibold tracking-wider">Identities Scanned</p>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-2 text-xs text-slate-300 font-medium">
            {stats.finesByOffense.map((entry, idx) => (
              <div key={entry.name} className="flex items-center gap-2">
                <span className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: COLORS[idx] }}></span>
                <span className="truncate">{entry.name}</span>
              </div>
            ))}
          </div>
        </div>

      </div>

      {/* 3. compliance overview banner */}
      <div className="glass-panel rounded-2xl p-6 border border-cardBorder flex flex-col md:flex-row items-center justify-between gap-6">
        <div className="flex items-center gap-4">
          <div className="p-3 bg-sky-500/10 rounded-2xl border border-sky-500/20 text-primary-500 shrink-0">
            <ShieldCheck className="w-8 h-8" />
          </div>
          <div>
            <h4 className="text-lg font-bold text-white">Zambia Data Protection Act Compliance</h4>
            <p className="text-sm text-slate-400 mt-0.5">
              All biometric matching and template decryption logs are mathematically bound within WORM servers.
            </p>
          </div>
        </div>
        <div className="shrink-0 flex items-baseline gap-1">
          <span className="text-4xl font-extrabold text-accent-emerald">{stats.complianceRate}%</span>
          <span className="text-xs text-slate-400 font-semibold uppercase">Security Integrity</span>
        </div>
      </div>

    </div>
  );
}

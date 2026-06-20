import React from 'react';
import LiveMap from '../components/LiveMap';
import ComplaintQueue from '../components/ComplaintQueue';

export default function Operations() {
  return (
    <div className="grid grid-cols-1 xl:grid-cols-3 gap-8 h-[calc(100vh-180px)] overflow-hidden animate-fade-in">
      
      {/* Left 2 columns: Live map tracker */}
      <div className="xl:col-span-2 flex flex-col h-full min-h-[400px]">
        <div className="flex-1 glass-panel rounded-2xl border border-cardBorder overflow-hidden flex flex-col">
          <div className="p-6 border-b border-cardBorder/40 flex justify-between items-center shrink-0">
            <div>
              <h3 className="text-lg font-bold text-white leading-none">Live Telemetry & Patrol Routes</h3>
              <p className="text-xs text-slate-400 mt-1">Real-time GPS status of enforcement officers in Lusaka District</p>
            </div>
            <div className="flex items-center gap-4 text-xs font-semibold">
              <div className="flex items-center gap-1.5 text-accent-emerald">
                <span className="w-2 h-2 rounded-full bg-accent-emerald animate-pulse"></span>
                <span>Active Patrolling</span>
              </div>
              <div className="flex items-center gap-1.5 text-accent-rose">
                <span className="w-2 h-2 rounded-full bg-accent-rose"></span>
                <span>Suspended / Blocked</span>
              </div>
            </div>
          </div>
          
          <div className="flex-1 relative">
            <LiveMap />
          </div>
        </div>
      </div>

      {/* Right Column: Citizen complaints queue */}
      <div className="h-full flex flex-col">
        <div className="flex-1 glass-panel rounded-2xl border border-cardBorder flex flex-col overflow-hidden h-full">
          <div className="p-6 border-b border-cardBorder/40 shrink-0">
            <h3 className="text-lg font-bold text-white leading-none">Citizen Complaints Board</h3>
            <p className="text-xs text-slate-400 mt-1">Pending grievances submitted via Citizen Identity App</p>
          </div>
          
          <div className="flex-1 overflow-y-auto p-6 min-h-0">
            <ComplaintQueue />
          </div>
        </div>
      </div>

    </div>
  );
}

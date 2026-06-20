import React from 'react';
import FineTariffTable from '../components/FineTariffTable';
import { DollarSign, ShieldAlert, CheckCircle } from 'lucide-react';

export default function Finance() {
  return (
    <div className="space-y-8 animate-fade-in">
      
      {/* Overview stats for finance */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="glass-panel rounded-2xl p-6 border border-cardBorder">
          <p className="text-xs font-semibold text-slate-400 uppercase tracking-wider">Treasury Balance (RTSA)</p>
          <h3 className="text-3xl font-extrabold text-white mt-2">ZMW 1,482,500</h3>
          <span className="text-[10px] text-accent-emerald font-semibold mt-2 block">✓ Direct settlement synchronized</span>
        </div>

        <div className="glass-panel rounded-2xl p-6 border border-cardBorder">
          <p className="text-xs font-semibold text-slate-400 uppercase tracking-wider">Pending Citations</p>
          <h3 className="text-3xl font-extrabold text-white mt-2">ZMW 324,800</h3>
          <span className="text-[10px] text-slate-400 font-semibold mt-2 block">1,248 outstanding violations</span>
        </div>

        <div className="glass-panel rounded-2xl p-6 border border-cardBorder">
          <p className="text-xs font-semibold text-slate-400 uppercase tracking-wider">Mobile Money Success Rate</p>
          <h3 className="text-3xl font-extrabold text-accent-emerald mt-2">99.8%</h3>
          <span className="text-[10px] text-slate-400 font-semibold mt-2 block">MTN / Airtel / Zamtel Integrations active</span>
        </div>
      </div>

      {/* Tariff table component and explanation */}
      <div className="grid grid-cols-1 xl:grid-cols-3 gap-8">
        
        {/* Tariff table takes 2 cols */}
        <div className="xl:col-span-2 glass-panel rounded-2xl border border-cardBorder overflow-hidden">
          <div className="p-6 border-b border-cardBorder/40">
            <h3 className="text-lg font-bold text-white leading-none">Traffic Violation Tariffs</h3>
            <p className="text-xs text-slate-400 mt-1">Official RTSA fine structure. Changes apply instantly to enforcer devices.</p>
          </div>
          <div className="p-6">
            <FineTariffTable />
          </div>
        </div>

        {/* Audit details / explanation card */}
        <div className="space-y-6">
          <div className="glass-panel rounded-2xl p-6 border border-cardBorder">
            <div className="flex gap-4 items-start">
              <div className="p-2.5 bg-rose-500/10 rounded-xl border border-rose-500/20 text-accent-rose shrink-0">
                <ShieldAlert className="w-5 h-5" />
              </div>
              <div>
                <h4 className="text-sm font-bold text-white">Tariff Tamper Protection</h4>
                <p className="text-xs text-slate-400 mt-1 leading-relaxed">
                  The C++ backend core automatically verifies the fine amount issued against the active tariff row in the database. 
                  Any manual override by the officer's mobile app triggers a cryptographic audit rejection and logs a security event.
                </p>
              </div>
            </div>
          </div>

          <div className="glass-panel rounded-2xl p-6 border border-cardBorder">
            <div className="flex gap-4 items-start">
              <div className="p-2.5 bg-emerald-500/10 rounded-xl border border-emerald-500/20 text-accent-emerald shrink-0">
                <CheckCircle className="w-5 h-5" />
              </div>
              <div>
                <h4 className="text-sm font-bold text-white">Direct Treasury Deposits</h4>
                <p className="text-xs text-slate-400 mt-1 leading-relaxed">
                  To comply with Smart Zambia e-government mandates, citizen payments do not pass through intermediate officer accounts. 
                  All collections route directly to the designated Ministry of Finance treasury code.
                </p>
              </div>
            </div>
          </div>
        </div>

      </div>

    </div>
  );
}

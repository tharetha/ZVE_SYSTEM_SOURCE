import React, { useState } from 'react';
import AuditLogViewer from '../components/AuditLogViewer';
import { 
  Lock, 
  RefreshCw, 
  Send, 
  ShieldAlert, 
  Cpu, 
  Database, 
  HardDriveUpload, 
  CheckCircle2,
  FileCheck2
} from 'lucide-react';

interface SettingsProps {
  alerts?: string[];
}

export default function Settings({ alerts = [] }: SettingsProps) {
  const [rotationStatus, setRotationStatus] = useState<string | null>(null);
  const [breachReportingActive, setBreachReportingActive] = useState(true);
  const [handoverStep, setHandoverStep] = useState(0);

  const rotateRootKeys = () => {
    setRotationStatus("Generating new P-256 ECDSA Root Keys...");
    setTimeout(() => {
      setRotationStatus("Broadcasting new signed key anchor to officer terminals...");
      setTimeout(() => {
        setRotationStatus("Root keys rotated. Audit log anchor hash updated.");
        setTimeout(() => setRotationStatus(null), 3000);
      }, 1500);
    }, 1500);
  };

  const advanceHandover = () => {
    if (handoverStep < 4) {
      setHandoverStep(prev => prev + 1);
    }
  };

  const resetHandover = () => {
    setHandoverStep(0);
  };

  return (
    <div className="space-y-8 animate-fade-in">
      
      {/* Top 2 Columns layout: Forensic log + Configurations */}
      <div className="grid grid-cols-1 xl:grid-cols-3 gap-8">
        
        {/* Left 2 columns: Audit log viewer */}
        <div className="xl:col-span-2 space-y-6">
          <div className="glass-panel rounded-2xl border border-cardBorder overflow-hidden">
            <div className="p-6 border-b border-cardBorder/40 flex justify-between items-center">
              <div>
                <h3 className="text-lg font-bold text-white leading-none">WORM Forensic Audit Ledger</h3>
                <p className="text-xs text-slate-400 mt-1">Append-only security log backed by cryptographic block chaining</p>
              </div>
            </div>
            
            <div className="p-6">
              <AuditLogViewer />
            </div>
          </div>

          {/* Live Alerts list */}
          <div className="glass-panel rounded-2xl border border-cardBorder p-6">
            <h3 className="text-lg font-bold text-white mb-4">System Event Log (Live Feed)</h3>
            <div className="space-y-2.5 max-h-48 overflow-y-auto pr-2">
              {alerts.length === 0 ? (
                <p className="text-xs text-slate-500 italic">No events broadcasted yet.</p>
              ) : (
                alerts.map((alert, i) => (
                  <div key={i} className="text-xs bg-[#0E1424] border border-cardBorder/50 rounded-xl p-3 flex gap-2 items-center text-slate-300">
                    <span className="w-1.5 h-1.5 rounded-full bg-accent-amber shrink-0"></span>
                    <span>{alert}</span>
                  </div>
                ))
              )}
            </div>
          </div>
        </div>

        {/* Right side: Security configuration & Handover strategy */}
        <div className="space-y-6">
          
          {/* Security Config */}
          <div className="glass-panel rounded-2xl p-6 border border-cardBorder">
            <h3 className="text-base font-bold text-white mb-4 flex items-center gap-2">
              <Cpu className="w-5 h-5 text-primary-500" />
              Cryptography & Integrity
            </h3>

            <div className="space-y-6">
              <div>
                <label className="text-xs font-semibold text-slate-400 uppercase tracking-wider block mb-2">
                  ECDSA P-256 Authority Keys
                </label>
                <button
                  onClick={rotateRootKeys}
                  disabled={rotationStatus !== null}
                  className="w-full flex items-center justify-center gap-2 bg-cardBg hover:bg-cardBg/80 border border-cardBorder hover:border-primary-500/40 text-slate-200 text-xs font-bold py-3 px-4 rounded-xl transition-all"
                >
                  <RefreshCw className={`w-4 h-4 text-primary-500 ${rotationStatus ? 'animate-spin' : ''}`} />
                  {rotationStatus ? 'Processing...' : 'Rotate Root Signing Keys'}
                </button>
                {rotationStatus && (
                  <p className="text-[10px] text-accent-amber font-semibold mt-2 animate-pulse">{rotationStatus}</p>
                )}
              </div>

              <div className="border-t border-cardBorder/40 pt-4">
                <div className="flex items-center justify-between">
                  <div>
                    <h4 className="text-xs font-bold text-white uppercase tracking-wider">Mandatory 24h Breach Reporting</h4>
                    <p className="text-[10px] text-slate-400 mt-0.5">Zambia Data Protection Act Section 52</p>
                  </div>
                  <button
                    onClick={() => setBreachReportingActive(!breachReportingActive)}
                    className={`w-12 h-6 rounded-full p-1 transition-all ${
                      breachReportingActive ? 'bg-primary-500' : 'bg-slate-700'
                    }`}
                  >
                    <div className={`w-4 h-4 rounded-full bg-white transition-all transform ${
                      breachReportingActive ? 'translate-x-6' : 'translate-x-0'
                    }`}></div>
                  </button>
                </div>
                <p className="text-[10px] text-slate-500 mt-2 leading-relaxed">
                  When enabled, any decryption error or chain breaks will auto-generate an encrypted report sent to the Data Protection Commissioner.
                </p>
              </div>
            </div>
          </div>

          {/* Government Takeover Strategy */}
          <div className="glass-panel rounded-2xl p-6 border border-cardBorder">
            <h3 className="text-base font-bold text-white mb-4 flex items-center gap-2">
              <Database className="w-5 h-5 text-accent-emerald" />
              Smart Zambia Institute Takeover
            </h3>

            <div className="space-y-4">
              <p className="text-xs text-slate-400 leading-relaxed">
                Execute this automated checklist to transfer data controller capabilities, biometric root secrets, and authority status to government custody.
              </p>

              {/* Progress bar */}
              <div className="w-full bg-[#0E1424] h-2 rounded-full overflow-hidden border border-cardBorder">
                <div 
                  className="bg-accent-emerald h-full transition-all duration-500" 
                  style={{ width: `${(handoverStep / 4) * 100}%` }}
                ></div>
              </div>

              {/* Steps checklist */}
              <div className="space-y-2 pt-2">
                <div className={`text-xs flex gap-2.5 items-center ${handoverStep >= 1 ? 'text-white font-semibold' : 'text-slate-500'}`}>
                  {handoverStep >= 1 ? <CheckCircle2 className="w-4 h-4 text-accent-emerald shrink-0" /> : <span className="w-4 h-4 rounded-full border border-slate-600 flex items-center justify-center text-[10px]">1</span>}
                  <span>Biometric keys migrated to Gov server</span>
                </div>
                <div className={`text-xs flex gap-2.5 items-center ${handoverStep >= 2 ? 'text-white font-semibold' : 'text-slate-500'}`}>
                  {handoverStep >= 2 ? <CheckCircle2 className="w-4 h-4 text-accent-emerald shrink-0" /> : <span className="w-4 h-4 rounded-full border border-slate-600 flex items-center justify-center text-[10px]">2</span>}
                  <span>Root authority certificates re-anchored</span>
                </div>
                <div className={`text-xs flex gap-2.5 items-center ${handoverStep >= 3 ? 'text-white font-semibold' : 'text-slate-500'}`}>
                  {handoverStep >= 3 ? <CheckCircle2 className="w-4 h-4 text-accent-emerald shrink-0" /> : <span className="w-4 h-4 rounded-full border border-slate-600 flex items-center justify-center text-[10px]">3</span>}
                  <span>Registry systems connected directly</span>
                </div>
                <div className={`text-xs flex gap-2.5 items-center ${handoverStep >= 4 ? 'text-white font-semibold' : 'text-slate-500'}`}>
                  {handoverStep >= 4 ? <CheckCircle2 className="w-4 h-4 text-accent-emerald shrink-0" /> : <span className="w-4 h-4 rounded-full border border-slate-600 flex items-center justify-center text-[10px]">4</span>}
                  <span>Data Controller authority status assigned</span>
                </div>
              </div>

              {handoverStep < 4 ? (
                <button
                  onClick={advanceHandover}
                  className="w-full mt-4 flex items-center justify-center gap-2 bg-accent-emerald/10 hover:bg-accent-emerald/20 border border-accent-emerald/30 text-accent-emerald text-xs font-bold py-3 px-4 rounded-xl transition-all"
                >
                  <HardDriveUpload className="w-4 h-4" />
                  Execute Next Handover Stage
                </button>
              ) : (
                <div className="space-y-2 mt-4">
                  <div className="bg-accent-emerald/10 border border-accent-emerald/30 text-accent-emerald rounded-xl p-3 text-xs flex gap-2 items-center font-bold">
                    <FileCheck2 className="w-5 h-5 shrink-0" />
                    <span>ZVE Custody Transferred to Government</span>
                  </div>
                  <button
                    onClick={resetHandover}
                    className="w-full text-center text-[10px] text-slate-500 hover:text-slate-400 underline py-2"
                  >
                    Reset Handover Checklist for Demo
                  </button>
                </div>
              )}
            </div>
          </div>

        </div>

      </div>

    </div>
  );
}

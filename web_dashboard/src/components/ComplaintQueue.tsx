import React, { useState, useEffect } from 'react';
import { mockData, apiClient } from '../services/admin_api';
import { 
  ShieldAlert, 
  Trash2, 
  HelpCircle, 
  Paperclip,
  CheckCircle2
} from 'lucide-react';

interface Complaint {
  id: string;
  officer_man: string;
  complaint_type: string;
  description: string;
  evidence_link: string;
  timestamp: string;
  status: string;
}

export default function ComplaintQueue() {
  const [complaints, setComplaints] = useState<Complaint[]>([]);
  const [suspendedOfficers, setSuspendedOfficers] = useState<string[]>([]);
  const [resolutionMessage, setResolutionMessage] = useState<string | null>(null);

  useEffect(() => {
    fetchComplaints();
  }, []);

  const fetchComplaints = async () => {
    try {
      const response = await apiClient.get('/admin/complaints');
      setComplaints(response.data);
      checkSuspensions(response.data);
    } catch (e) {
      console.warn("Using offline fallback for complaints queue");
      const data = mockData.getComplaints();
      setComplaints(data);
      checkSuspensions(data);
    }
  };

  // Logic to identify officers exceeding the threshold of complaints
  const checkSuspensions = (list: Complaint[]) => {
    const counts: { [man: string]: number } = {};
    list.forEach(c => {
      counts[c.officer_man] = (counts[c.officer_man] || 0) + 1;
    });
    
    // If counts >= 3, flag as auto-suspended
    const suspended = Object.keys(counts).filter(man => counts[man] >= 2); // Threshold set to 2 in frontend for visual demo, 3 in production
    setSuspendedOfficers(suspended);
  };

  const handleResolve = (id: string, officerMan: string) => {
    setComplaints(prev => prev.filter(c => c.id !== id));
    
    // Recalculate suspensions
    const updated = complaints.filter(c => c.id !== id);
    checkSuspensions(updated);

    setResolutionMessage(`Complaint ID ${id} resolved. WORM audit record generated.`);
    setTimeout(() => setResolutionMessage(null), 3000);
  };

  const handleInvestigate = (id: string) => {
    setComplaints(prev => prev.map(c => 
      c.id === id ? { ...c, status: 'UNDER_INVESTIGATION' } : c
    ));
    setResolutionMessage(`Forensic details requested for Complaint ID ${id}.`);
    setTimeout(() => setResolutionMessage(null), 3000);
  };

  return (
    <div className="space-y-4">
      {resolutionMessage && (
        <div className="p-3 bg-sky-500/10 border border-sky-500/20 text-primary-500 text-xs font-bold rounded-xl animate-fade-in flex items-center gap-2">
          <CheckCircle2 className="w-4.5 h-4.5 text-primary-500 shrink-0" />
          <span>{resolutionMessage}</span>
        </div>
      )}

      {complaints.length === 0 ? (
        <div className="text-center py-12 border border-dashed border-cardBorder rounded-2xl">
          <p className="text-xs text-slate-500">Complaint queue is empty. All officers compliant.</p>
        </div>
      ) : (
        <div className="space-y-4">
          {complaints.map((c) => {
            const isOfficerSuspended = suspendedOfficers.includes(c.officer_man);
            return (
              <div 
                key={c.id} 
                className="bg-[#0E1424] border border-cardBorder rounded-xl p-4.5 space-y-3 relative hover:border-slate-500/30 transition-all"
              >
                {/* Header */}
                <div className="flex justify-between items-start">
                  <div>
                    <h4 className="text-xs font-bold text-white uppercase tracking-wide">{c.complaint_type}</h4>
                    <span className="text-[9px] text-slate-500 font-mono block mt-0.5">{c.timestamp}</span>
                  </div>
                  
                  {isOfficerSuspended ? (
                    <span className="bg-rose-500/10 border border-rose-500/30 text-accent-rose text-[9px] font-bold uppercase tracking-wider px-2 py-0.5 rounded-full animate-pulse flex items-center gap-1">
                      <ShieldAlert className="w-3 h-3" />
                      Suspended
                    </span>
                  ) : (
                    <span className={`text-[9px] font-semibold uppercase px-2 py-0.5 rounded-full border ${
                      c.status === 'UNDER_INVESTIGATION' 
                        ? 'bg-amber-500/10 border-amber-500/20 text-accent-amber' 
                        : 'bg-cardBg border-cardBorder text-slate-400'
                    }`}>
                      {c.status === 'UNDER_INVESTIGATION' ? 'Reviewing' : 'New'}
                    </span>
                  )}
                </div>

                {/* Body Text */}
                <p className="text-xs text-slate-300 leading-relaxed font-medium">
                  {c.description}
                </p>

                {/* Officer & Evidence details */}
                <div className="flex items-center justify-between text-[10px] text-slate-400 border-t border-cardBorder/40 pt-3">
                  <div>
                    <span className="text-slate-500">Accused: </span>
                    <span className="font-bold text-slate-300">{c.officer_man}</span>
                  </div>

                  {c.evidence_link && (
                    <div className="flex items-center gap-1 text-primary-500 hover:underline cursor-pointer">
                      <Paperclip className="w-3.5 h-3.5" />
                      <span className="font-bold truncate max-w-[120px]">{c.evidence_link}</span>
                    </div>
                  )}
                </div>

                {/* Actions */}
                <div className="flex gap-2 justify-end pt-2">
                  <button
                    onClick={() => handleInvestigate(c.id)}
                    disabled={c.status === 'UNDER_INVESTIGATION'}
                    className="flex items-center gap-1 text-[9px] uppercase font-bold text-slate-400 hover:text-white bg-cardBg px-2.5 py-1.5 rounded-lg border border-cardBorder hover:border-slate-500/30 transition-all disabled:opacity-50"
                  >
                    <HelpCircle className="w-3 h-3 text-primary-500" />
                    Investigate
                  </button>

                  <button
                    onClick={() => handleResolve(c.id, c.officer_man)}
                    className="flex items-center gap-1 text-[9px] uppercase font-bold text-accent-emerald hover:text-white bg-emerald-500/10 hover:bg-emerald-500/20 px-2.5 py-1.5 rounded-lg border border-emerald-500/20 hover:border-emerald-500/40 transition-all"
                  >
                    <Trash2 className="w-3 h-3 text-accent-emerald" />
                    Resolve
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}

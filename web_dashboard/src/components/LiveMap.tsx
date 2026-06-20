import React, { useState, useEffect } from 'react';
import liveTelemetry, { OfficerTelemetry } from '../services/websocket';
import { Shield, Eye, ShieldAlert, Radio } from 'lucide-react';

export default function LiveMap() {
  const [officers, setOfficers] = useState<OfficerTelemetry[]>([]);
  const [selectedOfficer, setSelectedOfficer] = useState<OfficerTelemetry | null>(null);

  useEffect(() => {
    const unsubscribe = liveTelemetry.subscribeTelemetry((data) => {
      setOfficers(data);
      // Update selected officer data in real-time
      if (selectedOfficer) {
        const updated = data.find(o => o.manNumber === selectedOfficer.manNumber);
        if (updated) setSelectedOfficer(updated);
      }
    });

    return () => unsubscribe();
  }, [selectedOfficer]);

  // Map coordinates to SVG viewbox
  // Lusaka center is approx: Lat -15.4167, Lng 28.2833
  // Viewbox will be: 0 0 800 500
  const getCoordinates = (lat: number, lng: number) => {
    const minLat = -15.4600;
    const maxLat = -15.3800;
    const minLng = 28.2500;
    const maxLng = 28.3300;

    const x = ((lng - minLng) / (maxLng - minLng)) * 800;
    const y = 500 - (((lat - minLat) / (maxLat - minLat)) * 500); // Flip Y for screen coords
    return { x, y };
  };

  return (
    <div className="w-full h-full relative bg-[#0E1424] flex flex-col justify-end">
      
      {/* 1. Vector Map Canvas */}
      <svg className="w-full h-full min-h-[400px]" viewBox="0 0 800 500" xmlns="http://www.w3.org/2000/svg">
        {/* Background Grid Lines */}
        <defs>
          <pattern id="grid" width="40" height="40" patternUnits="userSpaceOnUse">
            <path d="M 40 0 L 0 0 0 40" fill="none" stroke="#1E2C4C" strokeWidth="0.5" opacity="0.3"/>
          </pattern>
        </defs>
        <rect width="100%" height="100%" fill="url(#grid)" />

        {/* Lusaka Primary Roads Simulation */}
        {/* Great East Road */}
        <path d="M 0 150 Q 400 200 800 250" fill="none" stroke="#25355D" strokeWidth="6" opacity="0.6" />
        <path d="M 0 150 Q 400 200 800 250" fill="none" stroke="#3A4F82" strokeWidth="1" strokeDasharray="5,5" opacity="0.8" />
        <text x="700" y="240" fill="#64748B" fontSize="10" fontWeight="bold">Great East Road</text>

        {/* Cairo Road */}
        <path d="M 350 0 L 400 500" fill="none" stroke="#25355D" strokeWidth="6" opacity="0.6" />
        <text x="415" y="450" fill="#64748B" fontSize="10" fontWeight="bold" transform="rotate(84 415 450)">Cairo Road</text>

        {/* Independence Avenue */}
        <path d="M 400 200 L 800 120" fill="none" stroke="#25355D" strokeWidth="4" opacity="0.5" />
        <text x="500" y="170" fill="#64748B" fontSize="10" fontWeight="bold" transform="rotate(-11 500 170)">Independence Ave</text>

        {/* Kafue Road */}
        <path d="M 400 200 L 150 500" fill="none" stroke="#25355D" strokeWidth="6" opacity="0.6" />
        <text x="210" y="450" fill="#64748B" fontSize="10" fontWeight="bold" transform="rotate(50 210 450)">Kafue Road</text>

        {/* Leopards Hill Road */}
        <path d="M 400 200 Q 550 350 800 480" fill="none" stroke="#25355D" strokeWidth="4" opacity="0.5" />

        {/* Live Officer Marker Anchors */}
        {officers.map(officer => {
          const { x, y } = getCoordinates(officer.lat, officer.lng);
          
          let color = '#10B981'; // Active Green
          if (officer.status === 'patrolling') color = '#0EA5E9'; // Sky Blue
          if (officer.status === 'stopped') color = '#F59E0B'; // Amber
          if (officer.status === 'suspended') color = '#F43F5E'; // Red

          const isSelected = selectedOfficer?.manNumber === officer.manNumber;

          return (
            <g key={officer.manNumber} className="cursor-pointer" onClick={() => setSelectedOfficer(officer)}>
              {/* Highlight selection ring */}
              {isSelected && (
                <circle cx={x} cy={y} r="18" fill="none" stroke="#0EA5E9" strokeWidth="1.5" className="animate-ping" />
              )}
              
              {/* Outer pulsing radar circle */}
              {officer.status !== 'suspended' && (
                <circle cx={x} cy={y} r="12" fill={color} opacity="0.25" className="animate-pulse" />
              )}
              
              {/* Center point */}
              <circle cx={x} cy={y} r="6" fill={color} stroke="#FFF" strokeWidth="1.5" />
              
              {/* Officer name tag overlay */}
              <text 
                x={x + 10} 
                y={y + 4} 
                fill="#FFF" 
                fontSize="9" 
                fontWeight="bold" 
                className="bg-background select-none pointer-events-none drop-shadow"
              >
                {officer.name.split(' ')[1]}
              </text>
            </g>
          );
        })}
      </svg>

      {/* 2. Map Overlay Control Panel */}
      <div className="absolute top-4 left-4 glass-panel p-4 rounded-xl border border-cardBorder max-w-xs space-y-3 pointer-events-auto">
        <div className="flex items-center gap-2 text-primary-500 font-bold text-xs uppercase tracking-wider">
          <Radio className="w-4 h-4 animate-pulse" />
          <span>ZVE Telemetry Grid</span>
        </div>
        <p className="text-[10px] text-slate-400 leading-normal">
          Refreshes location every 4s. Hover/Click on points to trace GPS coordinates and active stops.
        </p>
      </div>

      {/* 3. Selected Officer Detail Sheet */}
      {selectedOfficer && (
        <div className="absolute bottom-4 right-4 left-4 md:left-auto md:w-80 glass-panel border border-cardBorder rounded-xl p-5 animate-slide-up space-y-4">
          <div className="flex justify-between items-start">
            <div className="flex gap-3">
              <div className="p-2 bg-primary-500/10 rounded-lg text-primary-500 shrink-0">
                <Shield className="w-5 h-5" />
              </div>
              <div>
                <h4 className="text-sm font-bold text-white">{selectedOfficer.name}</h4>
                <p className="text-[10px] text-slate-400">MAN: {selectedOfficer.manNumber}</p>
              </div>
            </div>
            <button 
              onClick={() => setSelectedOfficer(null)} 
              className="text-xs text-slate-500 hover:text-slate-400 font-bold px-1.5 py-0.5"
            >
              ✕
            </button>
          </div>

          <div className="grid grid-cols-2 gap-2 text-xs border-t border-cardBorder/40 pt-3">
            <div>
              <span className="text-slate-500 block text-[9px] uppercase tracking-wider">Status</span>
              <span className={`font-semibold capitalize ${
                selectedOfficer.status === 'active' ? 'text-accent-emerald' :
                selectedOfficer.status === 'patrolling' ? 'text-primary-500' :
                selectedOfficer.status === 'stopped' ? 'text-accent-amber' : 'text-accent-rose font-bold'
              }`}>{selectedOfficer.status}</span>
            </div>
            <div>
              <span className="text-slate-500 block text-[9px] uppercase tracking-wider">Updated</span>
              <span className="text-slate-300 font-semibold">{selectedOfficer.timestamp}</span>
            </div>
          </div>

          {selectedOfficer.status === 'stopped' && selectedOfficer.lastStopDetails && (
            <div className="bg-[#0E1424] border border-accent-amber/20 rounded-lg p-2.5 text-xs text-slate-300 flex gap-2">
              <ShieldAlert className="w-4 h-4 text-accent-amber shrink-0 mt-0.5" />
              <div>
                <span className="text-accent-amber font-bold block text-[9px] uppercase">Active Stop</span>
                <p className="mt-0.5 leading-normal">{selectedOfficer.lastStopDetails}</p>
              </div>
            </div>
          )}

          {selectedOfficer.status === 'suspended' && (
            <div className="bg-rose-500/10 border border-rose-500/30 rounded-lg p-2.5 text-xs text-slate-300 flex gap-2">
              <ShieldAlert className="w-4 h-4 text-accent-rose shrink-0 mt-0.5" />
              <div>
                <span className="text-accent-rose font-bold block text-[9px] uppercase">Access Revoked</span>
                <p className="mt-0.5 leading-normal">API access has been automatically blocked due to citizen whistleblowing reports.</p>
              </div>
            </div>
          )}
        </div>
      )}

    </div>
  );
}

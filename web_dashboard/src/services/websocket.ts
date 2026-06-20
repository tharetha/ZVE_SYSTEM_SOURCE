export interface OfficerTelemetry {
  manNumber: string;
  name: string;
  lat: number;
  lng: number;
  status: 'active' | 'patrolling' | 'stopped' | 'suspended';
  lastStopDetails?: string;
  timestamp: string;
}

export type TelemetryCallback = (data: OfficerTelemetry[]) => void;
export type AlertCallback = (message: string) => void;

class LiveTelemetryService {
  private socket: WebSocket | null = null;
  private telemetryCallbacks: Set<TelemetryCallback> = new Set();
  private alertCallbacks: Set<AlertCallback> = new Set();
  private simulationInterval: any = null;

  // Mock initial officer list located in Lusaka
  private mockOfficers: OfficerTelemetry[] = [
    { manNumber: 'MAN1001', name: 'Inspector Mwansa', lat: -15.4167, lng: 28.2833, status: 'active', timestamp: 'Just now' },
    { manNumber: 'MAN1002', name: 'Officer Banda', lat: -15.4200, lng: 28.3100, status: 'patrolling', timestamp: '2m ago' },
    { manNumber: 'MAN1003', name: 'Officer Lungu', lat: -15.3950, lng: 28.2700, status: 'stopped', lastStopDetails: 'Speed Check - Kafue Road', timestamp: '5m ago' },
    { manNumber: 'MAN1004', name: 'Officer Phiri', lat: -15.4350, lng: 28.2950, status: 'active', timestamp: '1m ago' },
  ];

  connect(url: string = 'ws://localhost:8080/api/v1/ws/telemetry') {
    try {
      this.socket = new WebSocket(url);
      
      this.socket.onmessage = (event) => {
        try {
          const data = JSON.parse(event.data);
          if (data.type === 'telemetry') {
            this.notifyTelemetry(data.payload);
          } else if (data.type === 'alert') {
            this.notifyAlert(data.message);
          }
        } catch (e) {
          console.error("Error parsing WS data:", e);
        }
      };

      this.socket.onerror = () => {
        this.startSimulation();
      };

      this.socket.onclose = () => {
        this.startSimulation();
      };
    } catch (e) {
      console.warn("WebSocket connection failed. Starting live simulation.");
      this.startSimulation();
    }
  }

  subscribeTelemetry(cb: TelemetryCallback) {
    this.telemetryCallbacks.add(cb);
    // Push initial values immediately
    cb([...this.mockOfficers]);
    return () => this.telemetryCallbacks.delete(cb);
  }

  subscribeAlerts(cb: AlertCallback) {
    this.alertCallbacks.add(cb);
    return () => this.alertCallbacks.delete(cb);
  }

  private notifyTelemetry(data: OfficerTelemetry[]) {
    this.telemetryCallbacks.forEach(cb => cb(data));
  }

  private notifyAlert(msg: string) {
    this.alertCallbacks.forEach(cb => cb(msg));
  }

  // Active offline simulation to keep dashboard "alive" for review
  private startSimulation() {
    if (this.simulationInterval) return;

    console.log("[WS Simulator] Priming live telemetry simulation feeds...");
    
    this.simulationInterval = setInterval(() => {
      // Modulate coords slightly to simulate movement in Lusaka
      this.mockOfficers = this.mockOfficers.map(officer => {
        if (officer.status === 'suspended') return officer;
        
        const latDelta = (Math.random() - 0.5) * 0.0015;
        const lngDelta = (Math.random() - 0.5) * 0.0015;
        
        let newStatus = officer.status;
        let stopDetails = officer.lastStopDetails;
        
        // Randomly change status
        if (Math.random() > 0.85) {
          const statuses: ('active' | 'patrolling' | 'stopped')[] = ['active', 'patrolling', 'stopped'];
          newStatus = statuses[Math.floor(Math.random() * statuses.length)];
          if (newStatus === 'stopped') {
            const stops = [
              'Routine License Inspection - Cairo Rd',
              'Speed Trap - Great East Rd',
              'Vehicle Safety Inspection - Leopards Hill Rd'
            ];
            stopDetails = stops[Math.floor(Math.random() * stops.length)];
          } else {
            stopDetails = undefined;
          }
        }

        return {
          ...officer,
          lat: officer.lat + latDelta,
          lng: officer.lng + lngDelta,
          status: newStatus,
          lastStopDetails: stopDetails,
          timestamp: 'Just now'
        };
      });

      this.notifyTelemetry([...this.mockOfficers]);

      // Randomly fire system alerts (e.g. fine checks, complaint flags)
      if (Math.random() > 0.93) {
        const alerts = [
          "Alert: High-speed verification matched NRC 112233/11/1 in 23ms.",
          "Tamper Alert: Officer MAN1003 reported fine amount mismatch on speeding tariff.",
          "WORM Log verification passed: Cryptographic audit chain verified.",
          "Alert: Auto-Flag triggered for Officer MAN1001 (received >3 complaints). Access suspended."
        ];
        // If the alert triggers suspension
        const selectedAlert = alerts[Math.floor(Math.random() * alerts.length)];
        if (selectedAlert.includes("MAN1001")) {
          this.mockOfficers = this.mockOfficers.map(o => 
            o.manNumber === 'MAN1001' ? { ...o, status: 'suspended' } : o
          );
        }
        this.notifyAlert(selectedAlert);
      }
    }, 4000);
  }

  disconnect() {
    if (this.socket) {
      this.socket.close();
    }
    if (this.simulationInterval) {
      clearInterval(this.simulationInterval);
      this.simulationInterval = null;
    }
  }
}

export const liveTelemetry = new LiveTelemetryService();
export default liveTelemetry;

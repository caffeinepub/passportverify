import { Toaster } from "@/components/ui/sonner";
import { useCallback, useEffect, useState } from "react";
import { AdminDashboard } from "./components/AdminDashboard";
import { ApplyForm } from "./components/ApplyForm";
import { Header } from "./components/Header";
import { LandingPage } from "./components/LandingPage";
import { StatusLookup } from "./components/StatusLookup";
import { useActor } from "./hooks/useActor";
import { useInternetIdentity } from "./hooks/useInternetIdentity";

type View = "landing" | "apply" | "status" | "admin";

export default function App() {
  const { actor, isFetching } = useActor();
  const { identity } = useInternetIdentity();
  const [currentView, setCurrentView] = useState<View>("landing");
  const [isAdmin, setIsAdmin] = useState(false);

  const checkAdmin = useCallback(async () => {
    if (!identity || !actor || isFetching) {
      if (!identity) setIsAdmin(false);
      return;
    }
    try {
      const adminStatus = await actor.isCallerAdmin();
      setIsAdmin(adminStatus);
    } catch {
      setIsAdmin(false);
    }
  }, [identity, actor, isFetching]);

  useEffect(() => {
    checkAdmin();
  }, [checkAdmin]);

  const navigate = (view: View) => {
    setCurrentView(view);
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  return (
    <div className="min-h-screen bg-background">
      <Header
        currentView={currentView}
        onNavigate={navigate}
        isAdmin={isAdmin}
      />

      {currentView === "landing" && <LandingPage onNavigate={navigate} />}
      {currentView === "apply" && <ApplyForm />}
      {currentView === "status" && <StatusLookup />}
      {currentView === "admin" && <AdminDashboard />}

      <Toaster position="bottom-right" richColors />
    </div>
  );
}

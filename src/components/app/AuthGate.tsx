import { useEffect, useState, type FormEvent, type ReactNode } from "react";
import type { Session } from "@supabase/supabase-js";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import logoAsset from "@/assets/peak-logo.png.asset.json";

/** Sessione corrente: undefined = in caricamento, null = non autenticato. */
export function useSession() {
  const [session, setSession] = useState<Session | null | undefined>(undefined);
  useEffect(() => {
    const { data: sub } = supabase.auth.onAuthStateChange((_e, s) => setSession(s));
    supabase.auth.getSession().then(({ data }) => setSession(data.session));
    return () => sub.subscription.unsubscribe();
  }, []);
  return session;
}

export function AuthGate({ children }: { children: (session: Session) => ReactNode }) {
  const session = useSession();
  if (session === undefined) {
    return (
      <div className="app-bg flex items-center justify-center">
        <p className="hud text-muted-foreground">Caricamento…</p>
      </div>
    );
  }
  if (!session) return <LoginCard />;
  return <>{children(session)}</>;
}

/** Accesso riservato: niente registrazione dalla pagina (gli account autorizzati sono in gestionale_admin). */
function LoginCard() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState<string | null>(null);

  async function submit(e: FormEvent) {
    e.preventDefault();
    setBusy(true);
    setMsg(null);
    const { error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) setMsg("Accesso non riuscito. Controlla email e password.");
    setBusy(false);
  }

  return (
    <div className="app-bg flex items-center justify-center px-5 py-10">
      <div className="surface w-full max-w-sm p-7">
        <img src={logoAsset.url} alt="Peak Studio" className="mb-5 h-11 w-auto" />
        <p className="kicker">Area privata</p>
        <h1 className="title-xl mt-3">Peak Studio OS</h1>
        <form onSubmit={submit} className="mt-6 space-y-4">
          <div className="space-y-1.5">
            <Label htmlFor="email">Email</Label>
            <Input id="email" type="email" autoComplete="email" required value={email} onChange={(e) => setEmail(e.target.value)} />
          </div>
          <div className="space-y-1.5">
            <Label htmlFor="password">Password</Label>
            <Input id="password" type="password" autoComplete="current-password" minLength={8} required value={password} onChange={(e) => setPassword(e.target.value)} />
          </div>
          {msg && <p className="text-sm text-destructive">{msg}</p>}
          <Button type="submit" disabled={busy} className="h-12 w-full rounded-full text-base font-semibold">
            {busy ? "Attendi…" : "Accedi"}
          </Button>
        </form>
      </div>
    </div>
  );
}

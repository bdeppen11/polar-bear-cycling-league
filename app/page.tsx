"use client";

import { useMemo, useState } from "react";
import { ArrowUpRight, Bike, CalendarDays, Crown, Flag, Menu, Timer, Trophy, Users } from "lucide-react";

const demoTeams = [
  { name: "The Polar Bears", owner: "League Admin", points: 0, riders: 0 },
  { name: "Team TBD", owner: "Waiting for draft", points: 0, riders: 0 },
  { name: "Team TBD", owner: "Waiting for draft", points: 0, riders: 0 },
  { name: "Team TBD", owner: "Waiting for draft", points: 0, riders: 0 },
];

const rules = [
  ["Draft", "Snake draft · 90 seconds per pick"],
  ["Roster", "10–12 riders per team"],
  ["Scoring", "2027 UCI points earned during the calendar year"],
  ["Team total", "Only each team's seven highest-scoring riders count"],
  ["Trades", "Trades between league members are allowed"],
  ["Waivers & transfers", "None"],
];

export default function Home() {
  const [tab, setTab] = useState<"standings" | "rules">("standings");
  const [mobileOpen, setMobileOpen] = useState(false);
  const year = useMemo(() => new Date().getFullYear(), []);

  return (
    <main>
      <header className="topbar">
        <a className="brand" href="#">
          <span className="bear-mark">PB</span>
          <span>POLAR BEAR<br /><small>CYCLING LEAGUE</small></span>
        </a>
        <nav className={mobileOpen ? "nav open" : "nav"}>
          <button className={tab === "standings" ? "nav-link active" : "nav-link"} onClick={() => { setTab("standings"); setMobileOpen(false); }}>Standings</button>
          <button className={tab === "rules" ? "nav-link active" : "nav-link"} onClick={() => { setTab("rules"); setMobileOpen(false); }}>League rules</button>
          <a className="nav-link muted" href="#draft">Draft room <span className="soon">COMING SOON</span></a>
        </nav>
        <button className="menu-button" aria-label="Toggle menu" onClick={() => setMobileOpen(!mobileOpen)}><Menu size={21} /></button>
        <div className="season-pill">2027 SEASON</div>
      </header>

      <section className="hero">
        <div className="hero-photo" role="img" aria-label="Professional cycling in the mountains" />
        <div className="hero-shade" />
        <div className="hero-content">
          <div className="eyebrow"><span /> BOWDOIN COLLEGE · EST. 2027</div>
          <h1>THE RACE FOR<br /><em>THE POLAR BEAR CUP.</em></h1>
          <p>One draft. One season. Seven riders count.</p>
          <a className="hero-cta" href="#standings">VIEW LEAGUE STANDINGS <ArrowUpRight size={16} /></a>
        </div>
        <div className="hero-caption">2027 · MEN&apos;S PROFESSIONAL ROAD CYCLING</div>
      </section>

      <section className="ticker">
        <span><Bike size={15} /> OFFICIAL UCI POINTS</span><b>×</b>
        <span><Timer size={15} /> 90-SECOND PICKS</span><b>×</b>
        <span><Trophy size={15} /> TOP SEVEN SCORE</span><b>×</b>
        <span><Flag size={15} /> NO FREE AGENTS</span>
      </section>

      <section className="content" id="standings">
        <div className="section-head">
          <div>
            <div className="eyebrow dark">THE LEAGUE · {year === 2027 ? "2027" : "PRESEASON"}</div>
            <h2>{tab === "standings" ? "League standings" : "How we race."}</h2>
          </div>
          <div className="switcher">
            <button className={tab === "standings" ? "selected" : ""} onClick={() => setTab("standings")}>STANDINGS</button>
            <button className={tab === "rules" ? "selected" : ""} onClick={() => setTab("rules")}>RULES</button>
          </div>
        </div>

        {tab === "standings" ? (
          <div className="standings-wrap">
            <div className="table-head"><span>RANK</span><span>TEAM / OWNER</span><span>COUNTED RIDERS</span><span>UCI POINTS</span></div>
            {demoTeams.map((team, i) => (
              <div className="team-row" key={i}>
                <div className="rank">{String(i + 1).padStart(2, "0")}{i === 0 && <Crown size={14} />}</div>
                <div className="team-name"><strong>{team.name}</strong><small>{team.owner}</small></div>
                <div className="rider-count">{team.riders} / 7</div>
                <div className="points">{team.points.toLocaleString()} <small>PTS</small></div>
              </div>
            ))}
            <div className="empty-note"><Users size={17} /> Standings will come alive after the league draft.</div>
          </div>
        ) : (
          <div className="rules-grid">
            {rules.map(([label, value], i) => <div className="rule-card" key={label}><span>0{i + 1}</span><div><h3>{label}</h3><p>{value}</p></div></div>)}
          </div>
        )}
      </section>

      <section className="draft-strip" id="draft">
        <div className="draft-icon"><CalendarDays size={24} /></div>
        <div><div className="eyebrow">NEXT UP · THE DRAFT</div><h2>Order revealed 24 hours before.</h2><p>The draft order will be randomized and announced one day before draft night.</p></div>
        <div className="draft-spec"><strong>01:30</strong><small>PER PICK</small></div>
      </section>

      <footer>
        <div className="footer-brand"><span className="bear-mark">PB</span><span>POLAR BEAR<br /><small>CYCLING LEAGUE</small></span></div>
        <p>Built for the love of the ride. <span>Brunswick, Maine · Bowdoin College</span></p>
        <span className="footer-year">2027</span>
      </footer>
    </main>
  );
}

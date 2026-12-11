import 'dart:math' as math;

class LunarPhaseData {
  final double elongation,illumination,ageDays; final bool waxing; final String name;
  const LunarPhaseData(this.elongation,this.illumination,this.ageDays,this.waxing,this.name);
  factory LunarPhaseData.now()=>LunarPhaseData.calculate(DateTime.now().toUtc());
  factory LunarPhaseData.calculate(DateTime date) {
    final jd=date.millisecondsSinceEpoch/86400000.0+2440587.5,d=jd-2451545.0;
    double rad(double v)=>v*math.pi/180;
    double norm(double v)=>((v%360)+360)%360;
    final D=norm(297.8501921+12.190749117*d),M=norm(357.5291092+0.98560028*d),mp=norm(134.9633964+13.06499295*d);
    final c=6.289*math.sin(rad(mp))-2.100*math.sin(rad(M))+1.274*math.sin(rad(2*D-mp))+0.658*math.sin(rad(2*D))+0.214*math.sin(rad(2*mp))+0.110*math.sin(rad(D));
    final e=norm(D+c),illumination=((1-math.cos(rad(e)))/2).clamp(0.0,1.0).toDouble(),age=e/360*29.530588853;
    const names=['Neumond','Zunehmende Sichel','Erstes Viertel','Zunehmender Mond','Vollmond','Abnehmender Mond','Letztes Viertel','Abnehmende Sichel'];
    return LunarPhaseData(e,illumination,age,e<180,names[(e/45).round()%8]);
  }
}

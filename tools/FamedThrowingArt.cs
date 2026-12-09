// Draws the art of the famed throwing weapons: for each look a large inventory icon (70x140), a small icon (70x70)
// and an in-hand sprite (same size and placement as vanilla's).
//
// - Famed Heavy Javelins and Famed Heavy Throwing Axes (northern barbarians: dark brown and red, feathers, bone):
//   built on vanilla's own Heavy Javelins / Heavy Throwing Axes art. The vanilla picture is recolored region by region
//   (heads, shafts, haft, bag; by brightness, so the painted detail stays), then adornments are drawn on top at K times
//   the size and scaled down. The shape and placement stay vanilla's, so the in-hand sprite sits exactly like vanilla's.
// - Famed Spiked Bolas (goblins: dark green and black, spikes, shamanistic): drawn from scratch with five balls instead
//   of vanilla's three, in vanilla's frames.
// Inventory icons get vanilla's red famed glow; in-hand sprites get none (vanilla's famed weapons have none in hand).
//
// Use (Windows PowerShell):
//   Add-Type -ReferencedAssemblies System.Drawing -Path tools/FamedThrowingArt.cs
//   [FamedThrowingArt]::RenderAll('<vanilla ui icon folder>', '<vanilla in-hand sprite folder>', '<output folder>')
// The vanilla in-hand sprites are cut out of gfx/entity_icons.png with tools/crop_brush.ps1 (see README).
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class FamedThrowingArt
{
	const float K = 8f;								// supersampling factor of the drawn adornments
	static readonly Color Outline = Hex("#120d0a");

	static Color Hex(string h, int a = 255) { var c = ColorTranslator.FromHtml(h); return Color.FromArgb(a, c.R, c.G, c.B); }
	static PointF Big(PointF p) { return new PointF(p.X * K, p.Y * K); }
	static Pen MakePen(Color c, double w) { var p = new Pen(c, (float)(w * K)); p.LineJoin = LineJoin.Round; p.StartCap = LineCap.Round; p.EndCap = LineCap.Round; return p; }
	static double Lum(Color c) { return (0.299 * c.R + 0.587 * c.G + 0.114 * c.B) / 255.0; }
	static PointF Lerp(PointF a, PointF b, double t) { return new PointF((float)(a.X + (b.X - a.X) * t), (float)(a.Y + (b.Y - a.Y) * t)); }
	static Color Mix(Color a, Color b, double t) { return Color.FromArgb(a.A, (int)(a.R + (b.R - a.R) * t), (int)(a.G + (b.G - a.G) * t), (int)(a.B + (b.B - a.B) * t)); }

	// ---------------------------------------------------------------- palettes (dark to light, mapped by brightness)

	static Color[] Pal(params string[] hex) { var r = new Color[hex.Length]; for (int i = 0; i < hex.Length; i++) r[i] = Hex(hex[i]); return r; }
	static readonly Color[] BlackBronze = Pal("#0b0908", "#2a211b", "#5e4b3b", "#cbb69c");	// blackened bronze heads
	static readonly Color[] Ivory = Pal("#2b2118", "#8f7d62", "#d8cba8", "#fff8e6");			// bone heads, tusks, beads
	static readonly Color[] RedCopper = Pal("#140806", "#5a2414", "#b0603a", "#f0c090");		// dark red copper heads
	static readonly Color[] DarkBronze = Pal("#0e0907", "#3b2717", "#80603e", "#e6cfa4");		// dark bronze axe heads
	static readonly Color[] DarkWood = Pal("#0f0906", "#3a2213", "#8a5a35", "#c99a6a");		// dark-stained shafts and hafts
	static readonly Color[] BlackWood = Pal("#0a0605", "#24150c", "#5a3a24", "#a07a58");		// near-black stained wood
	static readonly Color[] DarkLeather = Pal("#0d0806", "#33200f", "#6e4a2c", "#b08a64");		// the bag, a shade darker

	// Recolor by brightness: the pixel's luminance picks a color on the palette; `amount` blends it with the original
	static Color MapLum(Color c, Color[] pal, double amount, double gamma = 1.0)
	{
		if (c.A == 0 || amount <= 0) return c;
		double l = Math.Pow(Math.Min(1, Lum(c) * 1.15), gamma) * (pal.Length - 1);
		int i = Math.Min(pal.Length - 2, (int)l);
		var m = Mix(pal[i], pal[i + 1], l - i);
		return Color.FromArgb(c.A, Mix(c, m, amount));
	}

	// ---------------------------------------------------------------- compositing

	// Draws with `draw` at K times the size and scales the result down to W x H
	static Bitmap Layer(int W, int H, Action<Graphics> draw)
	{
		using (var big = new Bitmap((int)(W * K), (int)(H * K), PixelFormat.Format32bppArgb))
		{
			using (var g = Graphics.FromImage(big)) { g.SmoothingMode = SmoothingMode.AntiAlias; g.Clear(Color.Transparent); if (draw != null) draw(g); }
			var small = new Bitmap(W, H, PixelFormat.Format32bppArgb);
			using (var g2 = Graphics.FromImage(small))
			{
				g2.InterpolationMode = InterpolationMode.HighQualityBicubic; g2.PixelOffsetMode = PixelOffsetMode.HighQuality;
				g2.Clear(Color.Transparent); g2.DrawImage(big, 0, 0, W, H);
			}
			return small;
		}
	}

	// Alpha-over: src on top of dst (in place). With `clip`, src only shows where dst already is (paint on the surface).
	static void Over(Bitmap dst, Bitmap src, bool clip = false)
	{
		for (int y = 0; y < dst.Height; y++) for (int x = 0; x < dst.Width; x++)
		{
			var s = src.GetPixel(x, y); if (s.A == 0) continue;
			var d = dst.GetPixel(x, y);
			float sa = s.A / 255f; if (clip) sa *= d.A / 255f;
			float da = d.A / 255f, oa = sa + da * (1 - sa);
			if (oa <= 0) continue;
			Func<int, int, int> m = (sc, dc) => (int)Math.Round((sc * sa + dc * da * (1 - sa)) / oa);
			dst.SetPixel(x, y, Color.FromArgb((int)Math.Round((clip ? da : oa) * 255), m(s.R, d.R), m(s.G, d.G), m(s.B, d.B)));
		}
	}

	// Famed glow: vanilla's soft red halo behind every famed item's inventory icon (166,66,53; ~110 alpha at the edge,
	// fading over ~7 px). Same measurements and code as the Winged Flail's.
	static void AddFamedGlow(Bitmap b)
	{
		int w = b.Width, h = b.Height, r = 4;
		var a = new float[w * h];
		for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) a[y * w + x] = b.GetPixel(x, y).A / 255f;
		var t = new float[w * h];
		for (int pass = 0; pass < 3; pass++)
		{
			for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
			{ float s = 0; for (int k = -r; k <= r; k++) { int xx = x + k; if (xx >= 0 && xx < w) s += a[y * w + xx]; } t[y * w + x] = s / (2 * r + 1); }
			for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
			{ float s = 0; for (int k = -r; k <= r; k++) { int yy = y + k; if (yy >= 0 && yy < h) s += t[yy * w + x]; } a[y * w + x] = s / (2 * r + 1); }
		}
		for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
		{
			var c = b.GetPixel(x, y);
			float ga = Math.Min(1f, a[y * w + x] * 2.4f) * (112f / 255f), fa = c.A / 255f, oa = fa + ga * (1 - fa);
			if (oa <= 0) continue;
			Func<int, int, int> mix = (fc, gc) => (int)Math.Round((fc * fa + gc * ga * (1 - fa)) / oa);
			b.SetPixel(x, y, Color.FromArgb((int)Math.Round(oa * 255), mix(c.R, 166), mix(c.G, 66), mix(c.B, 53)));
		}
	}

	// One picture: the recolored base (if any), a layer behind it, paint on its surface, a layer in front; then the glow
	static void Compose(string file, int W, int H, Bitmap recoloredBase, Action<Graphics> behind, Action<Graphics> paint, Action<Graphics> front, bool glow)
	{
		var result = Layer(W, H, behind);
		if (recoloredBase != null)
		{
			if (paint != null) using (var p = Layer(W, H, paint)) Over(recoloredBase, p, true);
			Over(result, recoloredBase);
		}
		if (front != null) using (var f = Layer(W, H, front)) Over(result, f);
		if (glow) AddFamedGlow(result);
		result.Save(file, ImageFormat.Png);
		result.Dispose();
	}

	// ---------------------------------------------------------------- shared adornments

	// A feather from `quill` pointing at angle `deg` (0 = right, 90 = down), `len` long and `wid` wide.
	// `vane` dark to light (2 colors), an optional `tip` band color near the end.
	static void Feather(Graphics g, PointF quill, double deg, double len, double wid, Color vane0, Color vane1, Color? tip)
	{
		var st = g.Save();
		g.TranslateTransform(quill.X * K, quill.Y * K); g.RotateTransform((float)deg);
		float L = (float)(len * K), Wd = (float)(wid * K);
		using (var path = new GraphicsPath())
		{
			path.AddBezier(0, 0, L * 0.12f, -Wd * 1.15f, L * 0.8f, -Wd * 1.2f, L, 0);	// upper vane, the wider one
			path.AddBezier(L, 0, L * 0.8f, Wd * 0.85f, L * 0.12f, Wd * 0.8f, 0, 0);	// lower vane
			path.CloseFigure();
			using (var br = new LinearGradientBrush(new PointF(0, -Wd), new PointF(0, Wd), vane1, vane0)) g.FillPath(br, path);
			if (tip.HasValue)
			{
				var clip = g.Clip; g.SetClip(path, CombineMode.Intersect);
				using (var b = new SolidBrush(tip.Value)) g.FillRectangle(b, L * 0.78f, -Wd, L * 0.25f, 2 * Wd);
				g.Clip = clip;
			}
			// barbs: a few darker strokes across the vane
			using (var pen = new Pen(Color.FromArgb(110, 0, 0, 0), Math.Max(1f, Wd * 0.09f)))
				for (int i = 1; i <= 5; i++) { float x = L * (0.12f + i * 0.13f); g.DrawLine(pen, x, 0, x - Wd * 0.5f, -Wd * 0.85f); g.DrawLine(pen, x, 0, x - Wd * 0.4f, Wd * 0.6f); }
			using (var pen = new Pen(Outline, K * 0.55f) { LineJoin = LineJoin.Round }) g.DrawPath(pen, path);
			using (var pen = new Pen(Color.FromArgb(200, 210, 200, 185), Math.Max(1f, Wd * 0.08f))) g.DrawLine(pen, 0, 0, L * 0.9f, 0);	// rachis
		}
		g.Restore(st);
	}

	// A small bone (knucklebone / bead) centred at c, w x h, turned by deg
	static void Bone(Graphics g, PointF c, double w, double h, double deg)
	{
		var st = g.Save();
		g.TranslateTransform(c.X * K, c.Y * K); g.RotateTransform((float)deg);
		float W = (float)(w * K), H = (float)(h * K);
		using (var path = new GraphicsPath())
		{
			path.AddEllipse(-W / 2, -H / 2, W * 0.42f, H); path.AddEllipse(W / 2 - W * 0.42f, -H / 2, W * 0.42f, H);
			path.AddRectangle(new RectangleF(-W * 0.32f, -H * 0.28f, W * 0.64f, H * 0.56f));
			using (var br = new LinearGradientBrush(new PointF(0, -H / 2), new PointF(0, H / 2), Hex("#fff6e0"), Hex("#9c8a6c"))) g.FillPath(br, path);
			using (var pen = new Pen(Outline, K * 0.45f)) g.DrawPath(pen, path);
		}
		g.Restore(st);
	}

	// A cord along points (a dark outline with a colored core), w wide (in pixels)
	static void Cord(Graphics g, Color c, double w, params PointF[] pts)
	{
		var big = new PointF[pts.Length]; for (int i = 0; i < pts.Length; i++) big[i] = Big(pts[i]);
		using (var o = MakePen(Outline, w + 0.6)) { if (big.Length > 2) g.DrawCurve(o, big); else g.DrawLine(o, big[0], big[1]); }
		using (var p = MakePen(c, w)) { if (big.Length > 2) g.DrawCurve(p, big); else g.DrawLine(p, big[0], big[1]); }
	}

	// ================================================================ heavy javelins

	// Where the bundle lies in one picture: from the butt of the shafts to the tips; W = bundle width; heads from THead
	// to the tip, the binding from TBind0 to TBind1 (fractions of butt..tip)
	public class JavView
	{
		public string Base, Out; public int W, H; public bool Glow;
		public PointF Butt, Tip; public float Wd, THead, TBind0, TBind1;
		public PointF At(double t, double s)	// t along the bundle, s across it in bundle widths (+ = lower right side)
		{
			double dx = Tip.X - Butt.X, dy = Tip.Y - Butt.Y, len = Math.Sqrt(dx * dx + dy * dy);
			double nx = -dy / len, ny = dx / len;
			if (ny < 0) { nx = -nx; ny = -ny; }	// "across" always points down-ish
			return new PointF((float)(Butt.X + dx * t + nx * s * Wd), (float)(Butt.Y + dy * t + ny * s * Wd));
		}
		public double T(double x, double y)
		{
			double dx = Tip.X - Butt.X, dy = Tip.Y - Butt.Y;
			return ((x - Butt.X) * dx + (y - Butt.Y) * dy) / (dx * dx + dy * dy);
		}
		public double Angle { get { return Math.Atan2(Tip.Y - Butt.Y, Tip.X - Butt.X) * 180 / Math.PI; } }	// pointing at the tip
		public float U { get { return Wd / 12f; } }	// size unit: 1 on the large icon
	}

	static Bitmap RecolorJav(JavView v, Color[] heads, double headAmt, Color[] shafts, double shaftAmt, Color[] bind, double bindAmt)
	{
		var b = new Bitmap(v.Base);
		var o = new Bitmap(b.Width, b.Height, PixelFormat.Format32bppArgb);
		for (int y = 0; y < b.Height; y++) for (int x = 0; x < b.Width; x++)
		{
			var c = b.GetPixel(x, y); double t = v.T(x + 0.5, y + 0.5);
			if (t >= v.THead) c = MapLum(c, heads, headAmt);
			else if (t >= v.TBind0 && t < v.TBind1) c = MapLum(c, bind ?? shafts, bind != null ? bindAmt : shaftAmt);
			else c = MapLum(c, shafts, shaftAmt);
			o.SetPixel(x, y, c);
		}
		b.Dispose();
		return o;
	}

	// Look 1, raven-fletched: blackened bronze heads, darker shafts, red cord bound below the heads, black feathers
	static void JavRaven(JavView v)
	{
		var baseImg = RecolorJav(v, BlackBronze, 1.0, DarkWood, 0.55, null, 0);
		double u = v.U, ang = v.Angle;
		Compose(v.Out, v.W, v.H, baseImg, null,
			g => {	// red cord wound three times around the binding
				for (int i = 0; i < 3; i++)
				{
					double t = v.TBind0 + (v.TBind1 - v.TBind0) * (0.2 + i * 0.3);
					using (var p = MakePen(Hex("#a01d14"), 1.4 * u)) g.DrawLine(p, Big(v.At(t, -0.7)), Big(v.At(t + 0.012, 0.7)));
				}
			},
			g => {	// feathers tied at the binding, hanging off the lower right side
				var knot = v.At((v.TBind0 + v.TBind1) / 2, 0.55);
				Cord(g, Hex("#a01d14"), 0.8 * u, knot, new PointF(knot.X + (float)(2 * u), knot.Y + (float)(3 * u)));
				var q = new PointF(knot.X + (float)(2 * u), knot.Y + (float)(3 * u));
				Feather(g, q, 72, 26 * u, 5.4 * u, Hex("#0c0b0d"), Hex("#56525e"), null);
				Feather(g, q, 97, 22 * u, 5.0 * u, Hex("#1a120c"), Hex("#6a4c34"), Hex("#9a1a12"));
				Feather(g, q, 48, 19 * u, 4.4 * u, Hex("#0c0b0d"), Hex("#46424e"), null);
			}, v.Glow);
	}

	// Look 2, bone-tipped: carved bone heads, red ochre bands painted on the shafts, a knucklebone rattle on a thong
	static void JavBone(JavView v)
	{
		var baseImg = RecolorJav(v, Ivory, 1.0, DarkWood, 0.3, DarkLeather, 0.7);
		double u = v.U;
		Compose(v.Out, v.W, v.H, baseImg, null,
			g => {
				foreach (double f in new[] { 0.25, 0.5, 0.75 })
				{
					double t = v.TBind0 * f;
					using (var p = MakePen(Hex("#9a2c16", 235), 2.0 * u)) g.DrawLine(p, Big(v.At(t, -0.8)), Big(v.At(t, 0.8)));
					using (var p = MakePen(Hex("#3a0c06", 200), 0.5 * u)) g.DrawLine(p, Big(v.At(t + 0.014, -0.8)), Big(v.At(t + 0.014, 0.8)));
				}
			},
			g => {
				var knot = v.At((v.TBind0 + v.TBind1) / 2, 0.5);
				var ends = new[] { new PointF(knot.X + (float)(1.5 * u), knot.Y + (float)(9 * u)), new PointF(knot.X + (float)(5.5 * u), knot.Y + (float)(7.5 * u)), new PointF(knot.X + (float)(8.5 * u), knot.Y + (float)(4 * u)) };
				foreach (var e in ends) Cord(g, Hex("#3a2414"), 0.6 * u, knot, Lerp(knot, e, 0.5), e);
				Bone(g, ends[0], 4.2 * u, 2.4 * u, 80); Bone(g, ends[1], 4.0 * u, 2.3 * u, 60); Bone(g, ends[2], 3.8 * u, 2.2 * u, 35);
			}, v.Glow);
	}

	static readonly Color[] DarkIron = Pal("#0a0a0a", "#2e2e2c", "#6a6964", "#c4c2b8");		// forged iron heads and shanks

	// A bear claw hanging from `root` toward angle deg: dark at the root, horn-pale at the hooked tip
	static void Claw(Graphics g, PointF root, double deg, double len)
	{
		var st = g.Save();
		g.TranslateTransform(root.X * K, root.Y * K); g.RotateTransform((float)deg);
		float L = (float)(len * K), W = (float)(len * 0.42 * K);
		using (var path = new GraphicsPath())
		{
			path.AddBezier(0, -W / 2, L * 0.4f, -W * 0.6f, L * 0.85f, -W * 0.2f, L, W * 0.55f);	// the curved back
			path.AddBezier(L, W * 0.55f, L * 0.7f, W * 0.15f, L * 0.35f, W * 0.45f, 0, W / 2);	// the inner curve
			path.CloseFigure();
			using (var br = new LinearGradientBrush(new PointF(0, 0), new PointF(L, 0), Hex("#140c08"), Hex("#b8a47c"))) g.FillPath(br, path);
			using (var pen = new Pen(Outline, K * 0.45f) { LineJoin = LineJoin.Round }) g.DrawPath(pen, path);
		}
		g.Restore(st);
	}

	// Look 3, chieftain's: angons, the throwing spears of chiefs: long iron shanks under barbed dark iron heads, set in
	// fire-hardened shafts ringed with burn marks and a red ochre band; the grip wound with grey wolf pelt bound in red
	// thong, and a string of bear claws hung below the heads
	static void JavChief(JavView v)
	{
		var baseImg = RecolorJav(v, DarkIron, 1.0, DarkWood, 0.75, DarkIron, 0.9);	// the binding becomes the iron shanks
		double u = v.U;
		Compose(v.Out, v.W, v.H, baseImg, null,
			g => {
				foreach (double t in new[] { 0.1, 0.16, 0.22 })	// burned rings near the butt
					using (var p = MakePen(Hex("#120804", 230), 1.1 * u)) g.DrawLine(p, Big(v.At(t, -0.8)), Big(v.At(t + 0.006, 0.8)));
				double tr = v.TBind0 - 0.06;	// red ochre band below the shanks
				using (var p = MakePen(Hex("#8e2414", 235), 2.2 * u)) g.DrawLine(p, Big(v.At(tr, -0.8)), Big(v.At(tr + 0.006, 0.8)));
				using (var p = MakePen(Hex("#b8b4a8", 220), 0.7 * u)) g.DrawLine(p, Big(v.At(v.TBind0, -0.8)), Big(v.At(v.TBind0 + 0.006, 0.8)));	// iron collar where the shank enters the wood
			},
			g => {
				// barbs at the base of the heads, flaring back on both sides
				foreach (double s in new[] { -1.0, 1.0 })
				{
					var pts = new[] { Big(v.At(v.THead + 0.05, s * 0.45)), Big(v.At(v.THead - 0.025, s * 1.0)), Big(v.At(v.THead + 0.005, s * 0.4)) };
					using (var b = new SolidBrush(s < 0 ? Hex("#6a6964") : Hex("#2e2e2c"))) g.FillPolygon(b, pts);
					using (var pen = new Pen(Outline, K * 0.5f) { LineJoin = LineJoin.Round }) g.DrawPolygon(pen, pts);
				}
				// grey wolf pelt wound round the grip: fur lying along the shafts, flaring out at the edges
				var rnd = new Random(7);
				double ang = v.Angle * Math.PI / 180, tg = v.TBind0 * 0.42;
				var c = v.At(tg, 0);
				double span = 6.0 * u / Math.Sqrt(Math.Pow(v.Tip.X - v.Butt.X, 2) + Math.Pow(v.Tip.Y - v.Butt.Y, 2));	// half the pelt length, as a fraction of the bundle
				using (var path = new GraphicsPath())
				{
					path.AddClosedCurve(new[] { Big(v.At(tg - span, -0.8)), Big(v.At(tg + span, -0.75)), Big(v.At(tg + span, 0.75)), Big(v.At(tg - span, 0.8)) }, 0.3f);
					using (var br = new LinearGradientBrush(Big(v.At(tg, -1)), Big(v.At(tg, 1)), Hex("#4e4840"), Hex("#1a1714"))) g.FillPath(br, path);
					// no outline: the fur drawn over it makes the edge
				}
				var cols = new[] { Hex("#121110"), Hex("#2e2a26"), Hex("#57514a"), Hex("#8a847a"), Hex("#b4ada2"), Hex("#3e342a") };
				for (int i = 0; i < 220; i++)
				{
					double along = (rnd.NextDouble() - 0.5) * 13 * u, across = (rnd.NextDouble() - 0.5) * 1.7 * v.Wd;
					bool edge = Math.Abs(across) > 0.55 * v.Wd;	// fur at the edges fringes outward, on top it lies along the shafts
					double a = ang + Math.PI + (across > 0 ? 1 : -1) * (edge ? 0.7 + rnd.NextDouble() * 0.6 : 0.1 + rnd.NextDouble() * 0.3);	// toward the butt
					double len = (edge ? 2.5 + rnd.NextDouble() * 2.5 : 1.5 + rnd.NextDouble() * 2.5) * u;
					var p0 = new PointF((float)(c.X + Math.Cos(ang) * along - Math.Sin(ang) * across), (float)(c.Y + Math.Sin(ang) * along + Math.Cos(ang) * across));
					var p1 = new PointF((float)(p0.X + Math.Cos(a) * len), (float)(p0.Y + Math.Sin(a) * len));
					using (var p = MakePen(cols[rnd.Next(cols.Length)], (0.45 + rnd.NextDouble() * 0.45) * u)) g.DrawLine(p, Big(p0), Big(p1));
				}
				foreach (double s in new[] { -1.0, 1.0 })	// red thong binding each end of the pelt
				{
					double t = tg + s * (5.5 * u) / Math.Sqrt(Math.Pow(v.Tip.X - v.Butt.X, 2) + Math.Pow(v.Tip.Y - v.Butt.Y, 2));
					using (var p = MakePen(Outline, 1.5 * u)) g.DrawLine(p, Big(v.At(t, -0.75)), Big(v.At(t + 0.01, 0.75)));
					using (var p = MakePen(Hex("#a01d14"), 1.0 * u)) g.DrawLine(p, Big(v.At(t, -0.75)), Big(v.At(t + 0.01, 0.75)));
				}
				// a string of bear claws tied on at the iron collar, hanging below the bundle
				var knot = v.At(v.TBind0 + 0.01, 0.6);
				var hang = new[] { new PointF(knot.X - (float)(1.5 * u), knot.Y + (float)(5.0 * u)), new PointF(knot.X + (float)(3.0 * u), knot.Y + (float)(8.0 * u)), new PointF(knot.X + (float)(8.0 * u), knot.Y + (float)(7.5 * u)), new PointF(knot.X + (float)(12.0 * u), knot.Y + (float)(4.0 * u)) };
				Cord(g, Hex("#3a2414"), 0.8 * u, knot, hang[0], hang[1], hang[2], hang[3]);
				Claw(g, hang[0], 96, 9.5 * u); Claw(g, hang[1], 88, 11 * u); Claw(g, hang[2], 78, 11 * u); Claw(g, hang[3], 68, 9.5 * u);
				using (var b = new SolidBrush(Hex("#a01d14"))) g.FillEllipse(b, (knot.X - (float)(1.2 * u)) * K, (knot.Y - (float)(1.2 * u)) * K, (float)(2.4 * u) * K, (float)(2.4 * u) * K);
				using (var pen = new Pen(Outline, K * 0.4f)) g.DrawEllipse(pen, (knot.X - (float)(1.2 * u)) * K, (knot.Y - (float)(1.2 * u)) * K, (float)(2.4 * u) * K, (float)(2.4 * u) * K);
			}, v.Glow);
	}

	// ================================================================ heavy throwing axes

	// Where the axe lies in one picture: the head (outline polygon), the haft (low end by the bag, high end under the
	// head), the top of the head's back (poll), the beard's lowest point, where blood drips off the head, and where
	// adornments are tied (the neck under the head, the bag's tie). U = size unit, 1 on the large icon.
	public class AxeView
	{
		public string Base, Out; public int W, H; public bool Glow; public float U;
		public PointF[] Head; public PointF HaftLow, HaftHigh, Poll, Beard, Neck; public PointF[] Drips; public PointF? BagTie;
		public PointF[] Ties;	// where each of the three hafts enters its head
		public bool InHead(double x, double y)
		{
			bool inside = false;
			for (int i = 0, j = Head.Length - 1; i < Head.Length; j = i++)
				if (((Head[i].Y > y) != (Head[j].Y > y)) && (x < (Head[j].X - Head[i].X) * (y - Head[i].Y) / (Head[j].Y - Head[i].Y) + Head[i].X)) inside = !inside;
			return inside;
		}
		public double HaftDist(double x, double y)	// distance from the haft's center line
		{
			double dx = HaftHigh.X - HaftLow.X, dy = HaftHigh.Y - HaftLow.Y;
			double t = Math.Max(0, Math.Min(1, ((x - HaftLow.X) * dx + (y - HaftLow.Y) * dy) / (dx * dx + dy * dy)));
			double px = HaftLow.X + dx * t - x, py = HaftLow.Y + dy * t - y;
			return Math.Sqrt(px * px + py * py);
		}
		public PointF OnHaft(double t) { return Lerp(HaftLow, HaftHigh, t); }
		public double HaftAngle { get { return Math.Atan2(HaftHigh.Y - HaftLow.Y, HaftHigh.X - HaftLow.X) * 180 / Math.PI; } }
		public RectangleF HeadBox { get { float x0 = 999, y0 = 999, x1 = -999, y1 = -999; foreach (var p in Head) { x0 = Math.Min(x0, p.X); y0 = Math.Min(y0, p.Y); x1 = Math.Max(x1, p.X); y1 = Math.Max(y1, p.Y); } return new RectangleF(x0, y0, x1 - x0, y1 - y0); } }
		public GraphicsPath HeadPath() { var p = new GraphicsPath(); var pts = new PointF[Head.Length]; for (int i = 0; i < Head.Length; i++) pts[i] = Big(Head[i]); p.AddPolygon(pts); return p; }
	}

	static Bitmap RecolorAxe(AxeView v, Color[] head, Color[] haft, double haftAmt)
	{
		var b = new Bitmap(v.Base);
		var o = new Bitmap(b.Width, b.Height, PixelFormat.Format32bppArgb);
		for (int y = 0; y < b.Height; y++) for (int x = 0; x < b.Width; x++)
		{
			var c = b.GetPixel(x, y);
			if (v.InHead(x + 0.5, y + 0.5)) c = MapLum(c, head, 1.0);
			else if (v.HaftDist(x + 0.5, y + 0.5) < 7 * v.U) c = MapLum(c, haft, haftAmt);
			else c = MapLum(c, DarkLeather, 0.45);	// the bag
			o.SetPixel(x, y, c);
		}
		b.Dispose();
		return o;
	}

	// Bands wound round the haft between fractions t0 and t1
	static void HaftWraps(Graphics g, AxeView v, double t0, double t1, int n, Color c, double width)
	{
		double a = (v.HaftAngle + 90) * Math.PI / 180, r = 4.4 * v.U;
		for (int i = 0; i < n; i++)
		{
			var p = v.OnHaft(t0 + (t1 - t0) * (i + 0.5) / n);
			var p0 = new PointF((float)(p.X - Math.Cos(a) * r), (float)(p.Y - Math.Sin(a) * r - 0.8 * v.U));
			var p1 = new PointF((float)(p.X + Math.Cos(a) * r), (float)(p.Y + Math.Sin(a) * r + 0.8 * v.U));
			using (var pen = MakePen(c, width * v.U)) g.DrawLine(pen, Big(p0), Big(p1));
		}
	}

	// Blood, clotted: dark in the hollows, a wet gloss on the lumps
	static readonly Color BloodDark = Hex("#1a0302"), BloodMid = Hex("#3a0805"), BloodWet = Hex("#5c100a"), BloodGloss = Hex("#a0463a");
	static readonly Color[] BloodStain = Pal("#0c0201", "#2a0604", "#5a120c", "#9a4a3e");	// dried blood over metal, by brightness

	// Look 1, blood-dipped: the cutting edge was dipped in an enemy's blood before battle. The blood ends in an
	// irregular, lumpy line across the head, has clotted in thick lumps, runs off the beard and the edge in drips,
	// and spattered the haft.
	static void AxeBlood(AxeView v)
	{
		var baseImg = RecolorAxe(v, BlackBronze, DarkWood, 0.55);
		float u = v.U; var box = v.HeadBox; var rnd = new Random(5);
		// where the blood ends: an irregular line across the head, a little over halfway toward the edge
		var edge = new List<PointF>();
		for (int i = 0; i <= 14; i++)
		{
			float y = box.Top - 2 + (box.Height + 4) * i / 14f;
			float x = box.Left + box.Width * (0.58f + 0.08f * (float)Math.Sin(i * 1.9) + 0.06f * (float)rnd.NextDouble());
			edge.Add(new PointF(x, y));
		}
		// Stain the metal itself, pixel by pixel, so its hammer marks and shading still show through the dried blood.
		// A few blotches of thinner stain let more of the metal through.
		Func<float, float> edgeX = y => {
			for (int i = 1; i < edge.Count; i++)
				if (y <= edge[i].Y) return edge[i - 1].X + (edge[i].X - edge[i - 1].X) * (y - edge[i - 1].Y) / (edge[i].Y - edge[i - 1].Y);
			return edge[edge.Count - 1].X;
		};
		var thin = new List<PointF>(); for (int i = 0; i < 4; i++) thin.Add(new PointF(box.Left + box.Width * (0.5f + 0.4f * (float)rnd.NextDouble()), box.Top + box.Height * (0.15f + 0.7f * (float)rnd.NextDouble())));
		for (int y = 0; y < baseImg.Height; y++) for (int x = 0; x < baseImg.Width; x++)
		{
			if (!v.InHead(x + 0.5, y + 0.5) || x + 0.5 < edgeX(y + 0.5f)) continue;
			var c = baseImg.GetPixel(x, y); if (c.A == 0) continue;
			double amt = 0.92;
			foreach (var t in thin) { double dx = (x - t.X) / (3.5 * u), dy = (y - t.Y) / (2.5 * u); if (dx * dx + dy * dy < 1) amt = 0.6; }
			baseImg.SetPixel(x, y, MapLum(c, BloodStain, amt, 0.9));
		}
		// the drips leave the head at its true lower edge: the lowest opaque pixel of each drip's column
		var drips = new List<PointF>();
		for (int di = 1; di < v.Drips.Length; di += 2)	// every other one: the blood is sparse
		{
			int x = (int)v.Drips[di].X;
			for (int y = baseImg.Height - 1; y >= 0; y--) if (baseImg.GetPixel(x, y).A > 160) { drips.Add(new PointF(x + 0.5f, y + 0.5f)); break; }
		}
		Compose(v.Out, v.W, v.H, baseImg, null,
			g => {	// (clipped to the head by Compose)
				// clots: the blood gathered in thick lumps along the line where it ends, each with a faint wet gloss
				for (int i = 0; i < 8; i++)
				{
					var e = edge[1 + rnd.Next(edge.Count - 2)];
					var c = new PointF(e.X + (float)rnd.NextDouble() * 1.5f * u, e.Y);
					float r = (0.8f + (float)rnd.NextDouble() * 1.2f) * u;
					using (var b = new SolidBrush(Color.FromArgb(225, i % 3 == 0 ? BloodDark : BloodMid))) g.FillEllipse(b, (c.X - r) * K, (c.Y - r * 0.8f) * K, 2 * r * K, 1.6f * r * K);
					using (var b = new SolidBrush(Color.FromArgb(90, BloodGloss))) g.FillEllipse(b, (c.X - r * 0.45f) * K, (c.Y - r * 0.55f) * K, r * 0.6f * K, r * 0.45f * K);
				}
				// spatter on the haft below the head
				for (int i = 0; i < 4; i++)
				{
					var c = v.OnHaft(0.55 + 0.45 * rnd.NextDouble()); c = new PointF(c.X + (float)(rnd.NextDouble() - 0.5) * 6 * u, c.Y);
					float r = (0.4f + (float)rnd.NextDouble() * 0.8f) * u;
					using (var b = new SolidBrush(BloodMid)) g.FillEllipse(b, (c.X - r) * K, (c.Y - r) * K, 2 * r * K, 2 * r * K);
				}
			},
			g => {	// drips running off the head: thick at the top, each ending in a round drop (not clipped)
				foreach (var d0 in drips)
				{
					var d = new PointF(d0.X, d0.Y + 0.5f * u);	// the drop hangs from the edge
					float len = (4 + (float)rnd.NextDouble() * 7) * u, w = (1.1f + (float)rnd.NextDouble() * 0.6f) * u;
					using (var path = new GraphicsPath())
					{
						path.AddBezier(Big(new PointF(d.X - w, d.Y - 2.5f * u)), Big(new PointF(d.X - w * 0.6f, d.Y + len * 0.4f)), Big(new PointF(d.X - w * 0.4f, d.Y + len * 0.8f)), Big(new PointF(d.X - w * 0.5f, d.Y + len)));
						path.AddBezier(Big(new PointF(d.X - w * 0.5f, d.Y + len)), Big(new PointF(d.X - w * 0.6f, d.Y + len + 1.3f * w)), Big(new PointF(d.X + w * 0.6f, d.Y + len + 1.3f * w)), Big(new PointF(d.X + w * 0.5f, d.Y + len)));
						path.AddBezier(Big(new PointF(d.X + w * 0.5f, d.Y + len)), Big(new PointF(d.X + w * 0.4f, d.Y + len * 0.8f)), Big(new PointF(d.X + w * 0.6f, d.Y + len * 0.4f)), Big(new PointF(d.X + w, d.Y - 2.5f * u)));
						path.CloseFigure();
						using (var br = new LinearGradientBrush(Big(new PointF(d.X, d.Y)), Big(new PointF(d.X, d.Y + len + w)), BloodMid, BloodDark)) g.FillPath(br, path);
						using (var pen = new Pen(Color.FromArgb(200, 20, 2, 2), K * 0.35f)) g.DrawPath(pen, path);
					}
					using (var b = new SolidBrush(Color.FromArgb(130, BloodGloss))) g.FillEllipse(b, (d.X - w * 0.35f) * K, (d.Y + len + 0.1f * w) * K, w * 0.4f * K, w * 0.35f * K);
				}
			}, v.Glow);
	}

	// Look 2, bone haft: the handle is a long bone, knuckled at both ends, lashed into a blackened head with sinew;
	// a tusk rises from the back of the head
	static void AxeBone(AxeView v)
	{
		var baseImg = RecolorAxe(v, BlackBronze, Ivory, 1.0);
		float u = v.U;
		Compose(v.Out, v.W, v.H, baseImg, null,
			g => { HaftWraps(g, v, 0.86, 0.98, 3, Hex("#b8a07a"), 0.9); },	// sinew lashing where bone meets iron
			g => {
				// knuckle at the bone's lower end, above the bag (the bag hides the rest)
				double a = (v.HaftAngle + 90) * Math.PI / 180;
				var k = v.OnHaft(0.06);
				foreach (int s in new[] { -1, 1 })
				{
					var c = new PointF((float)(k.X + Math.Cos(a) * s * 2.6 * u), (float)(k.Y + Math.Sin(a) * s * 2.6 * u));
					float r = 3.0f * u;
					using (var br = new LinearGradientBrush(Big(new PointF(c.X - r, c.Y - r)), Big(new PointF(c.X + r, c.Y + r)), Hex("#fff6e0"), Hex("#8c7a5c"))) g.FillEllipse(br, (c.X - r) * K, (c.Y - r) * K, 2 * r * K, 2 * r * K);
					using (var pen = new Pen(Outline, K * 0.5f)) g.DrawEllipse(pen, (c.X - r) * K, (c.Y - r) * K, 2 * r * K, 2 * r * K);
				}
				// tusk: set into the top of the head at its back, curving up and back like a horn
				var p = v.Poll;
				using (var path = new GraphicsPath())
				{
					path.AddBezier(Big(new PointF(p.X - 3.0f * u, p.Y)), Big(new PointF(p.X - 5 * u, p.Y - 7 * u)), Big(new PointF(p.X - 8 * u, p.Y - 13 * u)), Big(new PointF(p.X - 12 * u, p.Y - 17 * u)));
					path.AddBezier(Big(new PointF(p.X - 12 * u, p.Y - 17 * u)), Big(new PointF(p.X - 5 * u, p.Y - 13 * u)), Big(new PointF(p.X + 1 * u, p.Y - 7 * u)), Big(new PointF(p.X + 3.0f * u, p.Y)));
					path.CloseFigure();
					using (var br = new LinearGradientBrush(Big(new PointF(p.X - 6 * u, p.Y)), Big(new PointF(p.X + 3 * u, p.Y)), Hex("#fff6e0"), Hex("#8c7a5c"))) g.FillPath(br, path);
					using (var pen = MakePen(Color.FromArgb(120, 90, 70, 50), 0.35 * u))	// growth rings
						for (int i = 1; i <= 3; i++) g.DrawLine(pen, Big(new PointF(p.X - 2.6f * u - i * 1.2f * u, p.Y - i * 3.5f * u)), Big(new PointF(p.X + 2.2f * u - i * 1.7f * u, p.Y - i * 3.0f * u)));
					using (var pen = new Pen(Outline, K * 0.6f) { LineJoin = LineJoin.Round }) g.DrawPath(pen, path);
				}
				using (var b = new SolidBrush(Hex("#8a1a12"))) g.FillRectangle(b, (p.X - 3.4f * u) * K, (p.Y - 1.6f * u) * K, 6.8f * u * K, 2.2f * u * K);	// red binding at its root
				using (var pen = new Pen(Outline, K * 0.4f)) g.DrawRectangle(pen, (p.X - 3.4f * u) * K, (p.Y - 1.6f * u) * K, 6.8f * u * K, 2.2f * u * K);
			}, v.Glow);
	}

	// Look 3, feathered: each of the three axes carries one big feather, tied with red cord round its haft where it
	// enters the head (as on war tomahawks): raven, eagle and red-dyed; spirals etched on the blades
	static void AxeFeather(AxeView v)
	{
		var baseImg = RecolorAxe(v, RedCopper, BlackWood, 0.7);
		float u = v.U;
		Compose(v.Out, v.W, v.H, baseImg, null,
			g => {
				var box = v.HeadBox;	// etched spirals on the blade
				foreach (var c in new[] { new PointF(box.Left + box.Width * 0.45f, box.Top + box.Height * 0.3f), new PointF(box.Left + box.Width * 0.7f, box.Top + box.Height * 0.38f) })
				{
					var pts = new List<PointF>();
					for (int i = 0; i <= 28; i++) { double a = i * 0.45, r = 0.25 * u + i * 0.11 * u; pts.Add(Big(new PointF((float)(c.X + Math.Cos(a) * r), (float)(c.Y + Math.Sin(a) * r)))); }
					using (var pen = MakePen(Hex("#1e0b06", 230), 0.7 * u)) g.DrawLines(pen, pts.ToArray());
				}
				// (the feathers are tied on in front, one per axe)
			},
			g => {	// one feather per axe: each tied with a turn of red cord round its own haft, just under the head
				double ha = (v.HaftAngle + 90) * Math.PI / 180;
				var looks = new[] {
					new { Deg = 112.0, Len = 28.0, Wid = 6.4, V0 = Hex("#120e0c"), V1 = Hex("#56505e"), Tip = (Color?)null },				// raven
					new { Deg = 90.0, Len = 33.0, Wid = 7.2, V0 = Hex("#3a2414"), V1 = Hex("#f2ead8"), Tip = (Color?)Hex("#2a1a10") },		// eagle, dark tip
					new { Deg = 64.0, Len = 27.0, Wid = 6.2, V0 = Hex("#4a0c08"), V1 = Hex("#c0301c"), Tip = (Color?)Hex("#120e0c") } };	// red-dyed
				for (int i = 0; i < 3; i++)
				{
					var t = v.Ties[i]; var f = looks[i];
					var w0 = new PointF((float)(t.X - Math.Cos(ha) * 1.8 * u), (float)(t.Y - Math.Sin(ha) * 1.8 * u));
					var w1 = new PointF((float)(t.X + Math.Cos(ha) * 1.8 * u), (float)(t.Y + Math.Sin(ha) * 1.8 * u));
					using (var p = MakePen(Outline, 1.7 * u)) g.DrawLine(p, Big(w0), Big(w1));
					using (var p = MakePen(Hex("#a01d14"), 1.1 * u)) g.DrawLine(p, Big(w0), Big(w1));
					var q = new PointF(t.X, t.Y + 1.6f * u);	// hangs from just below the wrap, which stays in sight
					Feather(g, q, f.Deg, f.Len * u, f.Wid * u, f.V0, f.V1, f.Tip);
				}
			}, v.Glow);
	}

	// ================================================================ spiked bolas

	// Three builds, all rope, iron and stone, painted in vanilla's manner (twisted rope with dark twist marks, rough
	// mottled iron, short crude spikes, heavy dark outlines), each with one small adornment:
	// 1. five rough forged iron balls with crude spikes on hemp rope; dark rags tied at the knot
	// 2. two rough stones caged in riveted iron straps with spikes forged on, on black tarred rope; a dark green rag
	// 3. four hammered iron lumps with crude nails driven through, on hemp rope; a leather grip with black feathers
	public enum BolaKind { IronBalls, CagedStones, NailedLumps }

	public class BolaView
	{
		public string Out; public int W, H; public bool Glow;
		public PointF? Hold;		// where the rope is held (top), if it shows
		public PointF Knot;			// where the ropes meet
		public PointF[] Balls;		// the weights
		public float R;				// weight radius
	}

	public class BolaStyle
	{
		public BolaKind Kind;
		public Color Rope, RopeDark, RopeLight;
	}

	static readonly BolaStyle IronBalls = new BolaStyle { Kind = BolaKind.IronBalls, Rope = Hex("#6a5236"), RopeDark = Hex("#2a1e12"), RopeLight = Hex("#a08460") };
	static readonly BolaStyle CagedStones = new BolaStyle { Kind = BolaKind.CagedStones, Rope = Hex("#2a2420"), RopeDark = Hex("#080605"), RopeLight = Hex("#5e5248") };
	static readonly BolaStyle NailedLumps = new BolaStyle { Kind = BolaKind.NailedLumps, Rope = Hex("#584834"), RopeDark = Hex("#22180e"), RopeLight = Hex("#8c7656") };

	static readonly Color[] Iron = Pal("#1a1a18", "#5a5a54", "#a09e94", "#e2ded2");		// rough iron, dark to light
	static readonly Color[] Stone = Pal("#1e1a14", "#62584a", "#a49680", "#d8ccb4");		// field stone
	static readonly Color SpikeLit = Hex("#b4b2a8"), SpikeShade = Hex("#2e2e2a");
	static readonly Color Moss = Hex("#3a4824");

	// Points along a smooth curve through pts (small units), about `step` apart
	static List<PointF> Along(PointF[] pts, float step)
	{
		var res = new List<PointF>();
		using (var path = new GraphicsPath())
		{
			path.AddCurve(pts, 0.5f);
			path.Flatten(new Matrix(), 0.05f);
			var fp = path.PathPoints;
			res.Add(fp[0]); float acc = 0;
			for (int i = 1; i < fp.Length; i++)
			{
				float dx = fp[i].X - fp[i - 1].X, dy = fp[i].Y - fp[i - 1].Y;
				acc += (float)Math.Sqrt(dx * dx + dy * dy);
				if (acc >= step) { res.Add(fp[i]); acc = 0; }
			}
		}
		return res;
	}

	// Twisted rope through pts, w thick: a dark outline, the rope, then the twist: slanted dark grooves with a lit
	// strand after each, like vanilla's rope
	static void Rope(Graphics g, BolaStyle s, float w, params PointF[] pts)
	{
		var big = new PointF[pts.Length]; for (int i = 0; i < pts.Length; i++) big[i] = Big(pts[i]);
		using (var pen = MakePen(Outline, w + 0.9)) g.DrawCurve(pen, big, 0.5f);
		using (var pen = MakePen(s.Rope, w)) g.DrawCurve(pen, big, 0.5f);
		var pp = Along(pts, Math.Max(0.9f, w * 0.8f));
		float hw = w * 0.5f;
		for (int i = 1; i < pp.Count; i++)
		{
			PointF a = pp[i - 1], b = pp[i];
			double ang = Math.Atan2(b.Y - a.Y, b.X - a.X), n = ang + Math.PI / 2;
			double nx = Math.Cos(n), ny = Math.Sin(n), tx = Math.Cos(ang), ty = Math.Sin(ang);
			var g0 = new PointF((float)(b.X + nx * hw - tx * hw * 0.6), (float)(b.Y + ny * hw - ty * hw * 0.6));
			var g1 = new PointF((float)(b.X - nx * hw + tx * hw * 0.6), (float)(b.Y - ny * hw + ty * hw * 0.6));
			using (var pen = MakePen(s.RopeDark, Math.Max(0.3, w * 0.26))) g.DrawLine(pen, Big(g0), Big(g1));
			double up = ny > 0 ? -1 : 1;	// the side facing the light (up)
			var m = Lerp(a, b, 0.5);
			var l0 = new PointF((float)(m.X + up * nx * hw * 0.1), (float)(m.Y + up * ny * hw * 0.1));
			var l1 = new PointF((float)(m.X + up * nx * hw * 0.7 - tx * hw * 0.35), (float)(m.Y + up * ny * hw * 0.7 - ty * hw * 0.35));
			using (var pen = MakePen(Color.FromArgb(170, s.RopeLight), Math.Max(0.25, w * 0.18))) g.DrawLine(pen, Big(l0), Big(l1));
		}
	}

	// The rope from a to b, sagging a little
	static void RopeSag(Graphics g, BolaStyle s, float w, PointF a, PointF b, float sag)
	{
		Rope(g, s, w, a, new PointF((a.X + b.X) / 2 + sag * 0.3f, (a.Y + b.Y) / 2 + sag), b);
	}

	// A crude spike, rising at angle a from distance r0 of c: a tapered square spike whose upper-left face catches
	// the light; `bend` turns the tip aside like a badly forged or bent point
	static void CrudeSpike(Graphics g, PointF c, double r0, double a, double len, double halfW, double bend)
	{
		var root = new PointF((float)(c.X + Math.Cos(a) * r0), (float)(c.Y + Math.Sin(a) * r0));
		double n = a + Math.PI / 2;
		var s0 = new PointF((float)(root.X + Math.Cos(n) * halfW), (float)(root.Y + Math.Sin(n) * halfW));
		var s1 = new PointF((float)(root.X - Math.Cos(n) * halfW), (float)(root.Y - Math.Sin(n) * halfW));
		var tip = new PointF((float)(root.X + Math.Cos(a + bend) * len), (float)(root.Y + Math.Sin(a + bend) * len));
		bool s0Lit = -Math.Cos(n) - Math.Sin(n) > 0;	// s0 lies toward the upper left
		using (var b = new SolidBrush(s0Lit ? SpikeLit : SpikeShade)) g.FillPolygon(b, new[] { Big(s0), Big(tip), Big(root) });
		using (var b = new SolidBrush(s0Lit ? SpikeShade : SpikeLit)) g.FillPolygon(b, new[] { Big(root), Big(tip), Big(s1) });
		using (var pen = new Pen(Outline, K * 0.6f) { LineJoin = LineJoin.Round }) g.DrawPolygon(pen, new[] { Big(s0), Big(tip), Big(s1) });
	}

	// A rough body (iron ball or stone): lumpy outline, lit from the upper left, mottled, heavy dark outline
	static GraphicsPath RoughBody(Graphics g, PointF c, float rx, float ry, Color[] pal, Random rnd, int moss)
	{
		int m = 14; var pts = new PointF[m];
		for (int i = 0; i < m; i++)
		{
			double a = i * 2 * Math.PI / m, k = 0.92 + rnd.NextDouble() * 0.12;
			pts[i] = Big(new PointF((float)(c.X + Math.Cos(a) * rx * k), (float)(c.Y + Math.Sin(a) * ry * k)));
		}
		var path = new GraphicsPath();
		path.AddClosedCurve(pts, 0.4f);
		using (var br = new PathGradientBrush(path))
		{
			br.CenterPoint = Big(new PointF(c.X - rx * 0.35f, c.Y - ry * 0.4f));
			var blend = new ColorBlend(3); blend.Colors = new[] { pal[0], pal[1], pal[2] }; blend.Positions = new[] { 0f, 0.55f, 1f };
			br.InterpolationColors = blend;
			g.FillPath(br, path);
		}
		var clip = g.Clip; g.SetClip(path, CombineMode.Intersect);
		float R = Math.Max(rx, ry);
		for (int i = 0; i < 34; i++)	// pits, scale and worn bright spots
		{
			double a = rnd.NextDouble() * 2 * Math.PI, d = Math.Sqrt(rnd.NextDouble()) * R;
			float pr = R * (0.05f + (float)rnd.NextDouble() * 0.09f);
			var col = i % 3 == 0 ? Color.FromArgb(100, pal[3]) : Color.FromArgb(130, pal[0]);
			using (var b = new SolidBrush(col)) g.FillEllipse(b, (float)(c.X + Math.Cos(a) * d - pr) * K, (float)(c.Y + Math.Sin(a) * d - pr) * K, 2 * pr * K, 2 * pr * K);
		}
		for (int i = 0; i < moss; i++)	// a little moss and grime in the low, shaded side
		{
			double a = Math.PI * (0.1 + rnd.NextDouble() * 0.8), d = R * (0.5 + rnd.NextDouble() * 0.4);
			float pr = R * (0.08f + (float)rnd.NextDouble() * 0.08f);
			using (var b = new SolidBrush(Color.FromArgb(170, Moss))) g.FillEllipse(b, (float)(c.X + Math.Cos(a) * d - pr) * K, (float)(c.Y + Math.Sin(a) * d - pr) * K, 2 * pr * K, 2 * pr * K);
		}
		g.Clip = clip;
		using (var pen = new Pen(Outline, K * 0.8f) { LineJoin = LineJoin.Round }) g.DrawPath(pen, path);
		return path;
	}

	// 1. A rough forged iron ball with seven to nine crude spikes of uneven length
	static void IronBall(Graphics g, PointF c, float R, Random rnd)
	{
		int n = 7 + rnd.Next(3); double rot = rnd.NextDouble() * Math.PI * 2;
		for (int i = 0; i < n; i++)
		{
			double a = rot + i * 2 * Math.PI / n + (rnd.NextDouble() - 0.5) * 0.5;
			CrudeSpike(g, c, R * 0.82, a, R * (0.5 + rnd.NextDouble() * 0.35), R * (0.22 + rnd.NextDouble() * 0.08), (rnd.NextDouble() - 0.5) * 0.3);
		}
		RoughBody(g, c, R, R, Iron, rnd, 3).Dispose();
	}

	// 2. A rough stone caged in two crossing iron straps, riveted where they cross, spikes forged onto the strap ends
	static void CagedStone(Graphics g, PointF c, float R, Random rnd)
	{
		double rot = (rnd.NextDouble() - 0.5) * 0.8;
		Func<double, double, PointF> P = (x, y) => new PointF((float)(c.X + x * Math.Cos(rot) - y * Math.Sin(rot)), (float)(c.Y + x * Math.Sin(rot) + y * Math.Cos(rot)));
		foreach (var a in new[] { 0.0, Math.PI / 2, Math.PI, -Math.PI / 2, Math.PI / 4, -3 * Math.PI / 4 })	// strap ends, and two more along the straps
			CrudeSpike(g, c, R * 0.8, a + rot + (rnd.NextDouble() - 0.5) * 0.2, R * (0.45 + rnd.NextDouble() * 0.25), R * 0.16, (rnd.NextDouble() - 0.5) * 0.25);
		var body = RoughBody(g, c, R * 1.05f, R * 0.9f, Stone, rnd, 4);
		var clip = g.Clip; g.SetClip(body, CombineMode.Intersect);
		float sw = Math.Max(0.9f, R * 0.22f);
		var straps = new[] {
			new[] { P(-R * 1.1, R * 0.05), P(0, R * 0.28), P(R * 1.1, -R * 0.05) },
			new[] { P(R * 0.1, -R), P(-R * 0.18, 0), P(R * 0.05, R) } };
		foreach (var st in straps)
		{
			var big = new PointF[3]; for (int i = 0; i < 3; i++) big[i] = Big(st[i]);
			using (var pen = MakePen(Outline, sw + 0.8)) g.DrawCurve(pen, big);
			using (var pen = MakePen(Hex("#2e2e2c"), sw)) g.DrawCurve(pen, big);
			var lit = new PointF[3]; for (int i = 0; i < 3; i++) lit[i] = Big(new PointF(st[i].X - sw * 0.2f, st[i].Y - sw * 0.25f));
			using (var pen = MakePen(Color.FromArgb(160, SpikeLit), Math.Max(0.25, sw * 0.25))) g.DrawCurve(pen, lit);
		}
		g.Clip = clip; body.Dispose();
		foreach (var p in new[] { P(-R * 0.12, R * 0.15), P(-R * 0.75, R * 0.14), P(R * 0.7, R * 0.05) })	// rivets
		{
			float hr = Math.Max(0.6f, R * 0.1f);
			using (var b = new SolidBrush(Hex("#8a8880"))) g.FillEllipse(b, (p.X - hr) * K, (p.Y - hr) * K, 2 * hr * K, 2 * hr * K);
			using (var pen = new Pen(Outline, K * 0.35f)) g.DrawEllipse(pen, (p.X - hr) * K, (p.Y - hr) * K, 2 * hr * K, 2 * hr * K);
		}
	}

	// 3. A hammered iron lump, its facets catching the light differently, with crude nails driven through it
	static void NailedLump(Graphics g, PointF c, float R, Random rnd)
	{
		double rot = rnd.NextDouble() * Math.PI * 2;
		for (int i = 0; i < 5; i++)	// the nails' points stick out all round; some are bent
		{
			double a = rot + i * 2 * Math.PI / 5 + (rnd.NextDouble() - 0.5) * 0.5;
			double bend = i % 2 == 0 ? (rnd.NextDouble() - 0.5) * 0.9 : (rnd.NextDouble() - 0.5) * 0.2;
			CrudeSpike(g, c, R * 0.75, a, R * (0.6 + rnd.NextDouble() * 0.35), R * 0.11, bend);
		}
		int m = 7; var v = new PointF[m];
		for (int i = 0; i < m; i++)
		{
			double a = rot * 0.5 + i * 2 * Math.PI / m + (rnd.NextDouble() - 0.5) * 0.4, r = R * (0.82 + rnd.NextDouble() * 0.26);
			v[i] = new PointF((float)(c.X + Math.Cos(a) * r), (float)(c.Y + Math.Sin(a) * r));
		}
		var top = new PointF(c.X - R * 0.15f, c.Y - R * 0.2f);	// the facets meet a little up and left of center
		for (int i = 0; i < m; i++)	// each hammered facet lit by how much it faces the upper left
		{
			var p0 = v[i]; var p1 = v[(i + 1) % m];
			double fa = Math.Atan2((p0.Y + p1.Y) / 2 - c.Y, (p0.X + p1.X) / 2 - c.X);
			double lit = 0.5 + 0.5 * Math.Cos(fa + 3 * Math.PI / 4);
			var col = lit > 0.5 ? Mix(Iron[1], Iron[2], (lit - 0.5) * 2) : Mix(Iron[0], Iron[1], lit * 2);
			using (var b = new SolidBrush(col)) g.FillPolygon(b, new[] { Big(top), Big(p0), Big(p1) });
			using (var pen = MakePen(Color.FromArgb(110, 0, 0, 0), 0.2 + R * 0.03)) g.DrawLine(pen, Big(top), Big(p0));
		}
		using (var path = new GraphicsPath())
		{
			var bv = new PointF[m]; for (int i = 0; i < m; i++) bv[i] = Big(v[i]);
			path.AddPolygon(bv);
			var clip = g.Clip; g.SetClip(path, CombineMode.Intersect);
			for (int i = 0; i < 20; i++)	// pits and scale
			{
				double a = rnd.NextDouble() * 2 * Math.PI, d = Math.Sqrt(rnd.NextDouble()) * R;
				float pr = R * (0.05f + (float)rnd.NextDouble() * 0.08f);
				using (var b = new SolidBrush(i % 3 == 0 ? Color.FromArgb(90, Iron[3]) : Color.FromArgb(120, Iron[0]))) g.FillEllipse(b, (float)(c.X + Math.Cos(a) * d - pr) * K, (float)(c.Y + Math.Sin(a) * d - pr) * K, 2 * pr * K, 2 * pr * K);
			}
			g.Clip = clip;
			using (var pen = new Pen(Outline, K * 0.8f) { LineJoin = LineJoin.Round }) g.DrawPath(pen, path);
		}
		for (int i = 0; i < 2; i++)	// square nail heads hammered flat on the front
		{
			var p = new PointF(c.X + (i == 0 ? -0.3f : 0.35f) * R, c.Y + (i == 0 ? 0.25f : -0.1f) * R);
			float hr = Math.Max(0.6f, R * 0.13f);
			using (var b = new SolidBrush(Hex("#6c6a64"))) g.FillRectangle(b, (p.X - hr) * K, (p.Y - hr) * K, 2 * hr * K, 2 * hr * K);
			using (var pen = new Pen(Outline, K * 0.4f)) g.DrawRectangle(pen, (p.X - hr) * K, (p.Y - hr) * K, 2 * hr * K, 2 * hr * K);
		}
	}

	// A strip of torn cloth hanging from `at` toward angle `deg`: frayed bottom edge, a fold down its length
	static void Rag(Graphics g, PointF at, double deg, float len, float wid, Color col, Random rnd)
	{
		double a = deg * Math.PI / 180, n = a + Math.PI / 2;
		Func<double, double, PointF> P = (t, s) => new PointF((float)(at.X + Math.Cos(a) * t + Math.Cos(n) * s), (float)(at.Y + Math.Sin(a) * t + Math.Sin(n) * s));
		var pts = new List<PointF>();
		for (int i = 0; i <= 4; i++) pts.Add(Big(P(len * i / 4.0 * 0.85, -wid * (0.3 + 0.2 * i / 4.0) + Math.Sin(i * 1.7) * wid * 0.08)));
		pts.Add(Big(P(len, -wid * 0.3))); pts.Add(Big(P(len * 0.82, -wid * 0.05))); pts.Add(Big(P(len * 0.95, wid * 0.2)));	// frayed end
		pts.Add(Big(P(len * 0.78, wid * 0.45)));
		for (int i = 4; i >= 0; i--) pts.Add(Big(P(len * i / 4.0 * 0.78, wid * (0.3 + 0.15 * i / 4.0) + Math.Cos(i * 1.3) * wid * 0.08)));
		using (var path = new GraphicsPath())
		{
			path.AddPolygon(pts.ToArray());
			using (var br = new LinearGradientBrush(Big(P(0, -wid)), Big(P(0, wid)), Mix(col, Color.White, 0.18), Mix(col, Color.Black, 0.45))) g.FillPath(br, path);
			using (var pen = MakePen(Color.FromArgb(120, 0, 0, 0), Math.Max(0.25, wid * 0.1))) g.DrawLine(pen, Big(P(len * 0.1, wid * 0.05)), Big(P(len * 0.75, wid * 0.1)));
			using (var pen = new Pen(Outline, K * 0.5f) { LineJoin = LineJoin.Round }) g.DrawPath(pen, path);
		}
	}

	// The knot where the ropes meet: a lump of rope with its twist
	static void RopeKnot(Graphics g, BolaStyle s, PointF c, float r)
	{
		using (var b = new SolidBrush(s.Rope)) g.FillEllipse(b, (c.X - r) * K, (c.Y - r) * K, 2 * r * K, 2 * r * K);
		using (var pen = MakePen(s.RopeDark, Math.Max(0.3, r * 0.22)))
		{
			g.DrawArc(pen, (c.X - r * 0.7f) * K, (c.Y - r * 0.7f) * K, 1.4f * r * K, 1.4f * r * K, 200, 160);
			g.DrawLine(pen, Big(new PointF(c.X - r * 0.6f, c.Y + r * 0.3f)), Big(new PointF(c.X + r * 0.5f, c.Y - r * 0.1f)));
		}
		using (var pen = new Pen(Outline, K * 0.6f)) g.DrawEllipse(pen, (c.X - r) * K, (c.Y - r) * K, 2 * r * K, 2 * r * K);
	}

	// A leather-wrapped grip above the knot, with a few black feathers tucked into its top
	static void FeatherGrip(Graphics g, PointF knot, float R)
	{
		var top = new PointF(knot.X, knot.Y - R * 0.9f);
		using (var pen = MakePen(Outline, R * 0.6 + 0.9)) g.DrawLine(pen, Big(knot), Big(top));
		using (var pen = MakePen(Hex("#3a2618"), R * 0.6)) g.DrawLine(pen, Big(knot), Big(top));
		using (var pen = MakePen(Hex("#140c06"), Math.Max(0.3, R * 0.08)))	// the wrap's turns
			for (int i = 1; i <= 3; i++) { float y = knot.Y - R * 0.9f * i / 4f; g.DrawLine(pen, Big(new PointF(knot.X - R * 0.3f, y + R * 0.1f)), Big(new PointF(knot.X + R * 0.3f, y - R * 0.1f))); }
		float len = Math.Min(R * 1.7f, (top.Y - 1) / 0.95f);
		Feather(g, top, -118, len, len * 0.27, Hex("#0a0a0c"), Hex("#3a3640"), null);
		Feather(g, top, -88, len * 1.1, len * 0.28, Hex("#0a0a0c"), Hex("#46424c"), null);
		Feather(g, top, -64, len * 0.9, len * 0.26, Hex("#0a0a0c"), Hex("#3a3640"), null);
	}

	static void Bolas(BolaView v, BolaStyle s, int seed)
	{
		var rnd = new Random(seed);
		float rw = Math.Max(1.2f, v.R * (s.Kind == BolaKind.NailedLumps ? 0.24f : 0.3f));	// rope thickness
		Compose(v.Out, v.W, v.H, null,
			g => {
				if (v.Hold.HasValue) RopeSag(g, s, rw, v.Hold.Value, v.Knot, v.R * 0.15f);
				foreach (var b in v.Balls)
				{
					float dist = (float)Math.Sqrt((b.X - v.Knot.X) * (b.X - v.Knot.X) + (b.Y - v.Knot.Y) * (b.Y - v.Knot.Y));
					float sag = s.Kind == BolaKind.NailedLumps ? v.R * 0.15f : s.Kind == BolaKind.IronBalls ? dist * 0.1f : v.R * 0.4f;	// long ropes sag more
					RopeSag(g, s, rw, v.Knot, b, sag);
				}
				if (s.Kind == BolaKind.IronBalls)	// two dark rags tied at the knot, under the balls
				{
					Rag(g, v.Knot, 100, v.R * 1.7f, v.R * 0.6f, Hex("#24301c"), rnd);
					Rag(g, v.Knot, 70, v.R * 1.4f, v.R * 0.5f, Hex("#161614"), rnd);
				}
				if (s.Kind == BolaKind.CagedStones) Rag(g, v.Knot, 88, v.R * 1.1f, v.R * 0.45f, Hex("#24301c"), rnd);
				foreach (var b in v.Balls)
				{
					if (s.Kind == BolaKind.IronBalls) IronBall(g, b, v.R, rnd);
					else if (s.Kind == BolaKind.CagedStones) CagedStone(g, b, v.R, rnd);
					else NailedLump(g, b, v.R, rnd);
				}
				if (s.Kind == BolaKind.NailedLumps) FeatherGrip(g, v.Knot, v.R);
				else RopeKnot(g, s, v.Knot, rw * 1.15f);
			}, null, null, v.Glow);
	}

	// Famed bolas look 1: plain iron balls without spikes on a twisted rope, taken from the More Weapon Skins mod
	// (its alternate Spiked Bolas skin goblin_weapon_07_1, art by that mod's author; copies in tools/source_art/
	// more_weapon_skins). The inventory icons get the famed glow; the in-hand sprite is used as it is (it already sits
	// where the vanilla bolas do: left 10, right 50, top -60, bottom -2).
	public static void BolasFromSkin(string skinDir, string dir)
	{
		Compose(Path.Combine(dir, "goblin_weapon_07_named_01.png"), 70, 140, new Bitmap(Path.Combine(skinDir, "goblin_weapon_07_1.png")), null, null, null, true);
		Compose(Path.Combine(dir, "goblin_weapon_07_named_01_70x70.png"), 70, 70, new Bitmap(Path.Combine(skinDir, "goblin_weapon_07_1_70x70.png")), null, null, null, true);
		File.Copy(Path.Combine(skinDir, "icon_goblin_weapon_07_1.png"), Path.Combine(dir, "icon_named_goblin_weapon_07_01.png"), true);
	}

	// ================================================================ all pictures

	public static void RenderAll(string ui, string hand, string dir, string bolasSkin = null)
	{
		Directory.CreateDirectory(dir);
		// Heavy javelins: large icon, small icon, in hand (vanilla's layout of each)
		Func<string, string, int, int, bool, PointF, PointF, float, float, float, float, JavView> J = (b, o, w, h, glow, butt, tip, wd, th, tb0, tb1) =>
			new JavView { Base = b, Out = Path.Combine(dir, o), W = w, H = h, Glow = glow, Butt = butt, Tip = tip, Wd = wd, THead = th, TBind0 = tb0, TBind1 = tb1 };
		Action<int, Action<JavView>> jav = (n, look) => {
			look(J(Path.Combine(ui, "javelins_heavy_01.png"), "javelins_heavy_01_named_0" + n + ".png", 70, 140, true, new PointF(3, 137), new PointF(67, 3), 12, 0.63f, 0.46f, 0.63f));
			look(J(Path.Combine(ui, "javelins_heavy_01_70x70.png"), "javelins_heavy_01_named_0" + n + "_70x70.png", 70, 70, true, new PointF(6, 70), new PointF(64, 3), 10, 0.43f, 0.29f, 0.43f));
			look(J(Path.Combine(hand, "icon_javelins_heavy_01.png"), "icon_named_javelins_heavy_0" + n + ".png", 42, 76, false, new PointF(7, 74), new PointF(40, 2), 7, 0.53f, 0.31f, 0.42f));
		};
		jav(1, JavRaven); jav(2, JavBone); jav(3, JavChief);

		// Heavy throwing axes
		Action<int, Action<AxeView>> axe = (n, look) => {
			look(new AxeView { Base = Path.Combine(ui, "throwing_axes_heavy_01.png"), Out = Path.Combine(dir, "throwing_axes_heavy_01_named_0" + n + ".png"), W = 70, H = 140, Glow = true, U = 1f,
				Head = new[] { new PointF(9, 22), new PointF(60, 13), new PointF(72, 22), new PointF(72, 52), new PointF(60, 68), new PointF(46, 64), new PointF(52, 50), new PointF(44, 43), new PointF(30, 42), new PointF(9, 42) },
				HaftLow = new PointF(14, 66), HaftHigh = new PointF(22, 40), Poll = new PointF(18, 22), Beard = new PointF(52, 64), Neck = new PointF(29, 45), BagTie = new PointF(31, 75),
				Drips = new[] { new PointF(50, 64), new PointF(58, 66), new PointF(66, 58), new PointF(69, 45) },
				Ties = new[] { new PointF(17, 43), new PointF(22, 43), new PointF(28, 42) } });
			look(new AxeView { Base = Path.Combine(ui, "throwing_axes_heavy_01_70x70.png"), Out = Path.Combine(dir, "throwing_axes_heavy_01_named_0" + n + "_70x70.png"), W = 70, H = 70, Glow = true, U = 0.75f,
				Head = new[] { new PointF(23, 8), new PointF(60, 4), new PointF(71, 12), new PointF(71, 36), new PointF(62, 49), new PointF(48, 47), new PointF(54, 36), new PointF(48, 29), new PointF(30, 29), new PointF(23, 27) },
				HaftLow = new PointF(22, 42), HaftHigh = new PointF(30, 25), Poll = new PointF(29, 9), Beard = new PointF(53, 47), Neck = new PointF(37, 31), BagTie = new PointF(34, 48),
				Drips = new[] { new PointF(52, 47), new PointF(59, 48), new PointF(66, 42) },
				Ties = new[] { new PointF(27, 30), new PointF(31, 30), new PointF(36, 29) } });
			look(new AxeView { Base = Path.Combine(hand, "icon_throwing_axes_heavy_01.png"), Out = Path.Combine(dir, "icon_named_throwing_axes_heavy_0" + n + ".png"), W = 64, H = 50, Glow = false, U = 0.5f,
				Head = new[] { new PointF(32, 3), new PointF(55, 1), new PointF(65, 8), new PointF(65, 26), new PointF(56, 33), new PointF(47, 31), new PointF(50, 22), new PointF(45, 18), new PointF(33, 19) },
				HaftLow = new PointF(5, 45), HaftHigh = new PointF(35, 14), Poll = new PointF(36, 4), Beard = new PointF(49, 31), Neck = new PointF(39, 21), BagTie = null,
				Drips = new[] { new PointF(48, 31), new PointF(55, 32), new PointF(61, 27) },
				Ties = new[] { new PointF(30, 17), new PointF(33, 18), new PointF(36, 19) } });
		};
		axe(1, AxeBlood); axe(2, AxeBone); axe(3, AxeFeather);

		// Bolas: five spiked iron balls, two caged stones, four nailed iron lumps
		Action<BolaStyle, int, BolaView, BolaView, BolaView> bola = (s, n, large, small, inHand) => {
			large.Out = Path.Combine(dir, "goblin_weapon_07_named_0" + n + ".png"); large.W = 70; large.H = 140; large.Glow = true;
			small.Out = Path.Combine(dir, "goblin_weapon_07_named_0" + n + "_70x70.png"); small.W = 70; small.H = 70; small.Glow = true;
			inHand.Out = Path.Combine(dir, "icon_named_goblin_weapon_07_0" + n + ".png"); inHand.W = 40; inHand.H = 58; inHand.Glow = false;
			Bolas(large, s, 11 * n); Bolas(small, s, 13 * n); Bolas(inHand, s, 17 * n);
		};
		if (bolasSkin != null) BolasFromSkin(bolasSkin, dir);	// look 1 from More Weapon Skins (see BolasFromSkin)
		else bola(IronBalls, 1,
			// ropes of uneven length fanning out from the knot, as when swung and thrown; a free end to swing them by
			new BolaView { R = 9.5f, Hold = new PointF(6, 2), Knot = new PointF(24, 22), Balls = new[] { new PointF(54, 24), new PointF(16, 66), new PointF(50, 62), new PointF(26, 98), new PointF(52, 122) } },
			new BolaView { R = 7f, Hold = new PointF(2, -2), Knot = new PointF(14, 12), Balls = new[] { new PointF(40, 12), new PointF(57, 28), new PointF(20, 40), new PointF(42, 46), new PointF(58, 56) } },
			new BolaView { R = 4.2f, Hold = new PointF(3, 0), Knot = new PointF(10, 8), Balls = new[] { new PointF(26, 8), new PointF(33, 22), new PointF(12, 26), new PointF(24, 36), new PointF(31, 50) } });
		bola(CagedStones, 2,
			new BolaView { R = 12f, Knot = new PointF(36, 70), Balls = new[] { new PointF(47, 32), new PointF(24, 106) } },
			new BolaView { R = 12f, Hold = new PointF(35, -2), Knot = new PointF(35, 16), Balls = new[] { new PointF(19, 46), new PointF(51, 46) } },
			new BolaView { R = 7f, Hold = new PointF(20, 2), Knot = new PointF(20, 18), Balls = new[] { new PointF(11, 42), new PointF(29, 42) } });
		bola(NailedLumps, 3,
			new BolaView { R = 11f, Knot = new PointF(35, 28), Balls = new[] { new PointF(13, 64), new PointF(28, 82), new PointF(44, 82), new PointF(58, 64) } },
			new BolaView { R = 8.5f, Knot = new PointF(35, 17), Balls = new[] { new PointF(12, 38), new PointF(27, 50), new PointF(43, 50), new PointF(58, 38) } },
			new BolaView { R = 5f, Knot = new PointF(20, 15), Balls = new[] { new PointF(7, 32), new PointF(16, 42), new PointF(25, 42), new PointF(33, 32) } });
	}
}

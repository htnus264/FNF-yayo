package shaders;

import flixel.system.FlxAssets.FlxShader;

class CorruptMenuShader extends FlxShader
{
	@:glFragmentSource('
		#pragma header
		uniform float iTime;

		float rand(vec2 p)
		{
			return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
		}

		void main()
		{
			vec2 uv = openfl_TextureCoordv;
			float tick = floor(iTime * 10.0);

			// torn horizontal strips, a few at a time
			float row = floor(uv.y * 24.0);
			float tear = step(0.88, rand(vec2(row, tick)));
			uv.x += tear * (rand(vec2(tick, row)) - 0.5) * 0.12;

			// split colour channels
			float split = 0.004 + tear * 0.012;
			vec4 base = texture2D(bitmap, uv);
			float r = texture2D(bitmap, uv + vec2(split, 0.0)).r;
			float b = texture2D(bitmap, uv - vec2(split, 0.0)).b;
			vec3 col = vec3(r, base.g, b);

			// drain most of the colour and push it red
			float grey = dot(col, vec3(0.299, 0.587, 0.114));
			col = mix(col, vec3(grey), 0.55) * vec3(1.05, 0.55, 0.65);

			// scanlines, grain, dark edges
			col *= 0.85 + 0.15 * sin(openfl_TextureCoordv.y * 1400.0);
			col += (rand(openfl_TextureCoordv + fract(iTime)) - 0.5) * 0.08;
			col *= 1.0 - 0.9 * dot(openfl_TextureCoordv - 0.5, openfl_TextureCoordv - 0.5);

			gl_FragColor = vec4(col, base.a);
		}
	')
	public function new()
	{
		super();
		iTime.value = [0.0];
	}
}

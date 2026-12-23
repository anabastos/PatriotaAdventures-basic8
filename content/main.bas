REM PATRIOTA ADVENTURES
REM License: CC-BY.
REM Press Ctrl+R to run.

drv = driver()
print drv, ", detail type is: ", typeof(drv);

' Items
own_bullets = list()
alive_enemies = list()
leftShrapnels = list()
rightShrapnels = list()
bonuses = list()
enemy_shots = list()

' Stage
INTRO = 0
INSTRUCTION = 1
INGAME = 2
GAMEOVER = 3
LEVELSTART = 4
VICTORY = 5

' Screens
URSAL = 0
CUBA = 1
VENEZUELA = 2
CHINA = 3

'Stats
LIFES = 3
SPEED = 50
DROP_RATE = 10 ' chance (%) de um inimigo soltar o zap ao morrer
ENEMY_SHOT_SPEED = 45 ' pixels por segundo

' Enemys
LGBT_ENEMY = 0
MARX_ENEMY = 1

' Ritmo de cada fase, na ordem: FIESP, Cuba, Venezuela, China
FALL_SPEED = list(9, 11, 13, 13) ' queda dos inimigos, em pixels por segundo
SIDE_SPEED = list(25, 28, 30, 32) ' velocidade lateral de quem vem dos cantos
ENEMY_SHOT_TICKS = list(100, 80, 70, 60) ' um tiro inimigo a cada n ticks (60 = 1 segundo)
SPAWN_TICKS = list(25, 20, 18, 15) ' intervalo entre um inimigo e o proximo da wave

WAVE_PAUSE = 60 ' respiro entre uma wave e outra
WAVE_LIMIT = 900 ' depois de 15 segundos a proxima wave vem mesmo com ate
WAVE_LEFTOVER = 3 ' este tanto de inimigos ainda na tela

' Quem vem na wave
BANDEIRAS = 0
MISTURA = 1
FOICES = 2
' Por onde vem
LINHA = 0
CANTOS = 1

' Waves de cada fase: list(quem, por onde, quantos)
PHASE_WAVES = list
(
	list ' FIESP: so bandeiras, para pegar o jeito
	(
		list(BANDEIRAS, LINHA, 4),
		list(BANDEIRAS, LINHA, 6),
		list(BANDEIRAS, CANTOS, 4),
		list(BANDEIRAS, LINHA, 7),
		list(BANDEIRAS, CANTOS, 6)
	),
	list ' Cuba: aparecem as foices
	(
		list(BANDEIRAS, LINHA, 7),
		list(MISTURA, LINHA, 5),
		list(BANDEIRAS, CANTOS, 6),
		list(MISTURA, LINHA, 7),
		list(MISTURA, CANTOS, 6)
	),
	list ' Venezuela: foices tambem pelos cantos
	(
		list(MISTURA, LINHA, 7),
		list(BANDEIRAS, CANTOS, 8),
		list(FOICES, CANTOS, 4),
		list(MISTURA, LINHA, 8),
		list(FOICES, LINHA, 5),
		list(MISTURA, CANTOS, 8)
	),
	list ' China: so foices
	(
		list(FOICES, LINHA, 5),
		list(FOICES, CANTOS, 4),
		list(FOICES, LINHA, 7),
		list(FOICES, CANTOS, 6),
		list(FOICES, LINHA, 8),
		list(FOICES, CANTOS, 8)
	)
)

stage = INTRO
screen = URSAL

' RESOURCES

olavao = load_resource("olavao.quantized")
brasilolhochorando = load_resource("olho.quantized")

patriotrometro_0 = load_resource("patriotrometro0.quantized")
patriotrometro_1 = load_resource("patriotrometro1.quantized")
patriotrometro_2 = load_resource("patriotrometro2.quantized")
patriotrometro_3 = load_resource("patriotrometro3.quantized")

' Maps
fiesp_bg = load_resource("fiesp_bg.quantized")
cuba_bg = load_resource("cuba_bg.quantized")
venezuela_bg = load_resource("venezuela_bg.quantized")
china_bg = load_resource("china_bg.quantized")
inst_bg  = load_resource("inst_bg.quantized")

' Sprites
patriotaSprite = load_resource("patriota.sprite")
patriotaHitSprite = load_resource("patriota_atingido.sprite")
zapSprite = load_resource("zap.sprite")
bulletSprite = load_resource("bullet.sprite")

lgbtSprite = load_resource("lgbt.sprite")
foiceSprite = load_resource("foicemartelo.sprite")

srnd(ticks()) ' sorteio diferente a cada partida
'sfx 4096+1,860,0.2,1,380,0.01
' \say "harder better faster stonger" , 150, 70, 110, 90

REM next todo
REM - up, down, left,right e horizontais
REM esquema de fases
REM intro 
REM spawn de monstros

class point
    var x = 0
	var y = 0
endclass

def up(y, delta, speed)
	newY = y - delta * speed
	if newY < 0 then newY = 0
	return newY
enddef

def down(y, delta, speed)
	newY = y + delta * speed
	if newY >= 112 then newY = 111
	return newY
enddef

def moveRight(x, delta, speed)
	newX = x + delta * speed
	if newX > 150 then newX = 149
	return newX
enddef

def moveLeft(x, delta, speed)
	newX = x - delta * speed
	if newX < 0 then newX = 0
	return newX
enddef

class cBonus(point)
	def setPosition(xb, yb)
		x = xb
		y = yb
	enddef
endclass

' Comportamentos
DESCE = 0
DIAGONAL = 1

class cEnemy(point)
	kind = 0
	size = 0 ' largura e altura do sprite
	health = 0
	behavior = 0
	dirX = 0
	withDrop = false

	def setPosition(xe ,ye)
		x = xe
		y = ye
	enddef

	def setEnemyProperties(n)
		kind = n
		withDrop = rnd(1, 100) <= DROP_RATE
		if n = LGBT_ENEMY then
			size = 10
			health = 1
			behavior = DESCE
		elseif n = MARX_ENEMY then
			size = 6
			health = 2
			behavior = DESCE
		endif
	enddef

	' Entra por um canto da tela e atravessa na diagonal
	def setDiagonal(d)
		behavior = DIAGONAL
		dirX = d
	enddef

	def move(delta)
		if behavior = DIAGONAL then
			x = x + dirX * delta * get(SIDE_SPEED, screen)
			if x < 0 then
				x = 0
				dirX = 1
			elseif x > 160 - size then
				x = 160 - size
				dirX = -1
			endif
		endif
		y = y + delta * get(FALL_SPEED, screen)
		if y > 100 then
			y = 20
		endif
	enddef
endclass

def takeDamage(enemy, idx)
	enemy.health = enemy.health -1
	if enemy.health = 0 then
		remove(alive_enemies, idx)
		if enemy.withDrop then
			drop = new(cBonus)
			drop.setPosition(enemy.x, enemy.y)
			push(bonuses, drop)
		endif
	endif
enddef

' Dois retangulos (x, y, largura, altura) se encostam na tela?
def overlaps(ax, ay, aw, ah, bx, by, bw, bh)
	if ax + aw <= bx or bx + bw <= ax then
		return false
	endif
	if ay + ah <= by or by + bh <= ay then
		return false
	endif
	return true
enddef

' O tiro (4x4) encostou no inimigo? 1 pixel de folga em volta
def isShotTouching(shot, enemy)
	return overlaps(shot.x - 1, shot.y - 1, 6, 6, enemy.x, enemy.y, enemy.size, enemy.size)
enddef

' Um inimigo ou tiro (size x size) encostou no patriota? O sprite tem 15x20, mas com
' bastante vazio em volta, entao a conta e feita por partes
def isTouchingBody(ox, oy, size, p)
	' cabeca
	if overlaps(ox, oy, size, size, p.x + 4, p.y + 1, 6, 7) then
		return true
	endif
	' tronco e pernas
	if overlaps(ox, oy, size, size, p.x + 1, p.y + 8, 10, 12) then
		return true
	endif
	' braco com o celular
	return overlaps(ox, oy, size, size, p.x + 10, p.y + 4, 4, 7)
enddef

' O zap (8x8) e mais facil de pegar: vale o sprite inteiro do patriota,
' com celular e tudo, e mais 3 pixels de folga em volta
def isPickingUp(ox, oy, p)
	return overlaps(ox, oy, 8, 8, p.x - 3, p.y - 3, 21, 26)
enddef

' Texto com fundo escuro, para dar leitura em cima de qualquer cenario
' (cada letra da fonte do BASIC8 tem 8x8)
def caption(cx, cy, s, c)
	rectfill cx - 2, cy - 2, cx + len(s) * 8 + 1, cy + 9, rgba(0, 0, 0)
	text cx, cy, s, c
enddef

def heart(hx, hy, c)
	rectfill hx, hy, hx + 2, hy + 1, c
	rectfill hx + 4, hy, hx + 6, hy + 1, c
	rectfill hx, hy + 1, hx + 6, hy + 3, c
	rectfill hx + 1, hy + 4, hx + 5, hy + 4, c
	rectfill hx + 2, hy + 5, hx + 4, hy + 5, c
	rectfill hx + 3, hy + 6, hx + 3, hy + 6, c
enddef

' Um coracao por vida; os perdidos ficam cinza
def showLifes(n, hx, hy, gap)
	for idxLife = 0 to LIFES - 1
		if idxLife < n then
			heart(hx + idxLife * gap, hy, rgba(255, 50, 70))
		else
			heart(hx + idxLife * gap, hy, rgba(80, 80, 80))
		endif
	next
enddef

' Vidas no canto de cima, durante o jogo
def showStatus(n)
	rectfill 0, 0, 97, 12, rgba(0, 0, 0)
	text 4, 3, "VIDAS " + str(n), rgba(255, 255, 255)
	showLifes(n, 66, 3, 10)
enddef

def centered(cy, s, c)
	text (160 - len(s) * 8) / 2, cy, s, c
enddef

class cBullet(point)
    def setPosition(xb, yb)
	  x = xb
	  y = yb
	enddef
	
	def checkIfIsTouched(shots, instbullet, idxBullet, instenemy, idxEnemy)
    	if isShotTouching(instbullet, instenemy) then
			takeDamage(instenemy, idxEnemy)
			remove(shots, idxBullet)
			return 1
		endif
		return 0
	enddef
endclass
bullet = new(cBullet)

class cShrapnel(cBullet)
	
endclass

class cPatriota(point)
    def setPosition(xp, yp)
	    x = xp
	    y = yp
	enddef
	
	life = 3
	bulletSpeed = 170
	bulletSpawn = 20
	niobioLvl = 0
	indestructableTime = 0
	x = 45
	y = 80

	def updatePosition(delta)
	    px = x
	    py = y
		' LEFT UP
		if btn(2) and btn(0) then
			px = moveLeft(x, delta, SPEED / 2)
			py = up(y, delta, SPEED / 2)
		' RIGHT UP
		elseif btn(1) and btn(2) then
			px = moveRight(x, delta, SPEED / 2)
			py = up(y, delta, SPEED / 2)
		' RIGHT DOWN
		elseif btn(1) and btn(3) then
			px = moveRight(x, delta, SPEED / 2)
			py = down(y, delta, SPEED / 2)
		' LEFT DOWN
		elseif btn(0) and btn(3) then
			px = moveLeft(x, delta, SPEED / 2)
			py = down(y, delta, SPEED / 2)
		' LEFT
		elseif btn(0) then
			px = moveLeft(x, delta, SPEED)
	    ' RIGHT
		elseif btn(1) then
			px = moveRight(x, delta, SPEED)
		' UP
		elseif btn(2) then
			py = up(y, delta, SPEED)
	    ' DOWN
		elseif btn(3) then
			py = down(y, delta, SPEED)
		endif

	setPosition(px, py)
	' pisca vermelho depois de um golpe, enquanto esta invencivel
	if indestructableTime mod 12 >= 6 then
		spr patriotaHitSprite, x, y
	else
		spr patriotaSprite, x, y
	endif
    enddef
	
	def decreaseHealth()
		life = life - 1
	enddef
	
	def resetHealth()
		life = 3
	enddef
	
	def powerUp()
		if niobioLvl < 3 then
			niobioLvl = niobioLvl + 1
		endif
	enddef

	' Cada golpe tira uma vida e da 1 segundo de invencibilidade
	def takeHit()
		if indestructableTime = 0 then
			decreaseHealth()
			indestructableTime = 60
		endif
	enddef

	def updateIndestructable()
		if indestructableTime > 0 then
			indestructableTime = indestructableTime - 1
		endif
	enddef
endclass

def debugMouse()
	touch 0, tx, ty, tb0
	text 30, 30, "MOUSE AT " + str(tx) + "," + str(ty), rgba(5, 255, 255)
enddef

def spawnNewBullet(origin)
	bullet = new(cBullet)
	bullet.setPosition(origin.x + 10, origin.y)
	push(own_bullets, bullet)
enddef

def spawnNewShrapnels(origin)
	leftShrapnel = new(cShrapnel)
	leftShrapnel.setPosition(origin.x + 9, origin.y - 2)
	push(leftShrapnels, leftShrapnel)
	
	rightShrapnel = new(cShrapnel)
	rightShrapnel.setPosition(origin.x + 14, origin.y - 2)
	push(rightShrapnels, rightShrapnel)
enddef

' Verifica se o tiro acertou algum inimigo (e remove os dois da tela)
def hitAnyEnemy(shots, shot, idxShot)
	hit = 0
	if len(alive_enemies) > 0 then
		for idxEnemy = len(alive_enemies) - 1 to 0 step -1
			instenemy = get(alive_enemies, idxEnemy)
			if shot.checkIfIsTouched(shots, shot, idxShot, instenemy, idxEnemy) = 1 then
				hit = 1
				exit
			endif
		next
	endif
	return hit
enddef

' Estilhacos: dir = -1 para a esquerda, 1 para a direita
def setShrapnels(shrapnels, delta, origin, dir)
	if len(shrapnels) > 0 then
		' de tras pra frente, porque remove da lista durante o laco
		for idxShrapnels = len(shrapnels) - 1 to 0 step -1
			instShrapnel = get(shrapnels, idxShrapnels)
			if hitAnyEnemy(shrapnels, instShrapnel, idxShrapnels) = 0 then
				if instShrapnel.y = 0 then
					remove(shrapnels, idxShrapnels)
				else
					newY = up(instShrapnel.y, delta, origin.bulletSpeed)
					if dir < 0 then
						newX = moveLeft(instShrapnel.x, delta, origin.bulletSpeed / 8)
					else
						newX = moveRight(instShrapnel.x, delta, origin.bulletSpeed / 8)
					endif
					instShrapnel.setPosition(newX, newY)
					line newX, newY, newX + dir, newY - 1, 1
				endif
			endif
		next
	endif
enddef

b = 0
def setBullets(delta, origin)
	setShrapnels(leftShrapnels, delta, origin, -1)
	setShrapnels(rightShrapnels, delta, origin, 1)

	' Set bullets position
	if len(own_bullets) > 0 then
		for idxBullet = len(own_bullets) - 1 to 0 step -1
			instbullet = get(own_bullets, idxBullet)
			newY = up(instbullet.y, delta, origin.bulletSpeed)
			instbullet.setPosition(instbullet.x, newY)
			spr bulletSprite, instbullet.x, instbullet.y

			' Remove bullets that hit an enemy or are on top
			if hitAnyEnemy(own_bullets, instbullet, idxBullet) = 0 then
				if instbullet.y = 0 then
					remove(own_bullets, idxBullet)
				endif
			endif
		next
	endif

	' b = ticks contados para o spawn de outra bala
	b = b + 1
    if b >= origin.bulletSpawn then
		spawnNewBullet(origin)
		if origin.niobioLvl >= 3 then
			spawnNewShrapnels(origin)
		endif
		b = 0
	endif
enddef

class cEnemyShot(point)
	kind = 0
	velX = 0
	velY = 0

	def setPosition(xb, yb)
		x = xb
		y = yb
	enddef

	def setVelocity(vx, vy)
		velX = vx
		velY = vy
	enddef

	def move(delta)
		x = x + velX * delta
		y = y + velY * delta
	enddef

	def isOutside()
		return x < -4 or x > 160 or y < 8 or y > 128
	enddef
endclass

' A bandeira solta glitter reto pra baixo; a foice mira no patriota
def newEnemyShot(enemy, p)
	eshot = new(cEnemyShot)
	eshot.kind = enemy.kind
	eshot.setPosition(enemy.x + enemy.size / 2 - 2, enemy.y + enemy.size / 2 - 2)
	eshot.setVelocity(0, ENEMY_SHOT_SPEED)
	if enemy.kind = MARX_ENEMY then
		aimX = p.x + 4 - eshot.x
		aimY = p.y + 8 - eshot.y
		dist = sqr(aimX * aimX + aimY * aimY)
		if dist > 0 then
			eshot.setVelocity(aimX / dist * ENEMY_SHOT_SPEED, aimY / dist * ENEMY_SHOT_SPEED)
		endif
	endif
	return eshot
enddef

def drawEnemyShot(sx, sy, n, k)
	border = rgba(255, 255, 255)
	core = rgba(255, 0, 77)
	if n = LGBT_ENEMY then
		' glitter: vai trocando de cor
		if k mod 16 < 4 then
			core = rgba(255, 163, 0)
		elseif k mod 16 < 8 then
			core = rgba(0, 135, 81)
		elseif k mod 16 < 12 then
			core = rgba(41, 173, 255)
		endif
	endif
	rectfill sx, sy, sx + 3, sy + 3, border
	rectfill sx + 1, sy + 1, sx + 2, sy + 2, core
enddef

enemyShotTick = 0
def setEnemyShots(delta, p)
	' sorteia quem atira
	enemyShotTick = enemyShotTick + 1
	if enemyShotTick >= get(ENEMY_SHOT_TICKS, screen) then
		enemyShotTick = 0
		if len(alive_enemies) > 0 then
			' rnd(0, 0) da erro no BASIC8, entao sozinho ele atira sem sorteio
			idxShooter = 0
			if len(alive_enemies) > 1 then
				idxShooter = rnd(0, len(alive_enemies) - 1)
			endif
			shooter = get(alive_enemies, idxShooter)
			' so atira do alto: rente ao chao nao daria tempo de desviar
			if shooter.y < 70 then
				push(enemy_shots, newEnemyShot(shooter, p))
			endif
		endif
	endif

	if len(enemy_shots) > 0 then
		for idxEnemyShot = len(enemy_shots) - 1 to 0 step -1
			enemyShot = get(enemy_shots, idxEnemyShot)
			enemyShot.move(delta)
			if isTouchingBody(enemyShot.x, enemyShot.y, 4, p) then
				p.takeHit()
				remove(enemy_shots, idxEnemyShot)
			elseif enemyShot.isOutside() then
				remove(enemy_shots, idxEnemyShot)
			else
				drawEnemyShot(enemyShot.x, enemyShot.y, enemyShot.kind, enemyShotTick)
			endif
		next
	endif
enddef

def setEnemies(delta, patriota)
	for e in alive_enemies
		e.move(delta)
		if e.kind = MARX_ENEMY then
			spr foiceSprite, e.x, e.y
		else
			spr lgbtSprite, e.x, e.y
		endif
	next
	for bonusInst in bonuses
		spr zapSprite, bonusInst.x, bonusInst.y + 20
	next
enddef

' Cria o inimigo n (0 a count - 1) da wave w
def newEnemy(w, n)
	count = get(w, 2)
	enemy = new(cEnemy)
	if get(w, 0) = FOICES or (get(w, 0) = MISTURA and n mod 2 = 1) then
		enemy.setEnemyProperties(MARX_ENEMY)
	else
		enemy.setEnemyProperties(LGBT_ENEMY)
	endif
	if get(w, 1) = CANTOS then
		' alterna canto esquerdo e direito
		if n mod 2 = 0 then
			enemy.setPosition(0, 18)
			enemy.setDiagonal(1)
		else
			enemy.setPosition(160 - enemy.size, 18)
			enemy.setDiagonal(-1)
		endif
	else
		' espalha a linha pela largura da tela
		enemy.setPosition(8 + n * 134 / (count - 1), 16)
	endif
	return enemy
enddef

waveIdx = 0 ' wave atual da fase
spawned = 0 ' quantos inimigos dela ja entraram
waveTick = 0
clearTick = 0 ' ha quanto tempo a tela esta limpa

def startWave(n)
	waveIdx = n
	spawned = 0
	waveTick = 0
enddef

' Limpa a tela e volta para a primeira wave da fase
def resetPhase()
	clear(alive_enemies)
	clear(enemy_shots)
	clear(own_bullets)
	clear(leftShrapnels)
	clear(rightShrapnels)
	enemyShotTick = 0
	startWave(0)
enddef

' Solta os inimigos da wave e chama a proxima.
' Devolve true quando a fase acabou
def updateWaves()
	phaseW = get(PHASE_WAVES, screen)
	currentW = get(phaseW, waveIdx)
	if spawned < get(currentW, 2) then
		if waveTick mod get(SPAWN_TICKS, screen) = 0 then
			push(alive_enemies, newEnemy(currentW, spawned))
			spawned = spawned + 1
		endif
	else
		isLast = waveIdx = len(phaseW) - 1
		if len(alive_enemies) = 0 then
			if isLast then
				return true
			endif
			' tela limpa: respira e segue
			clearTick = clearTick + 1
			if clearTick >= WAVE_PAUSE then
				clearTick = 0
				startWave(waveIdx + 1)
				return false
			endif
		elseif waveTick >= WAVE_LIMIT and len(alive_enemies) <= WAVE_LEFTOVER and not isLast then
			startWave(waveIdx + 1)
			return false
		endif
	endif
	waveTick = waveTick + 1
	return false
enddef
def levelName()
	if screen = URSAL then
		return "FIESP"
	elseif screen = CUBA then
		return "CUBA"
	elseif screen = VENEZUELA then
		return "VENEZUELA"
	endif
	return "CHINA"
enddef

patriota = new(cPatriota)

iNiobioWarning = 0
def setPatriota(delta, patriota)
	patriota.updateIndestructable()
	patriota.updatePosition(delta)
	
	if len(alive_enemies) > 0 then
		for enemyIdx = 0 to len(alive_enemies) - 1
			enemyInst = get(alive_enemies, enemyIdx)
			if isTouchingBody(enemyInst.x, enemyInst.y, enemyInst.size, patriota) then
				patriota.takeHit()
			endif
		 next
	endif
	
	if len(bonuses) > 0 then
		for bonusIdx = len(bonuses) - 1 to 0 step -1
			bonusInst = get(bonuses, bonusIdx)
			if isPickingUp(bonusInst.x, bonusInst.y + 20, patriota) then
				patriota.powerUp()
				remove(bonuses, bonusIdx)
			endif
		next
	endif

	if patriota.niobioLvl = 0 then
		patriota.bulletSpeed = 100
		patriota.bulletSpawn = 20
		img patriotrometro_0, 2, 105
	elseif patriota.niobioLvl = 1 then
		patriota.bulletSpeed = 200
		patriota.bulletSpawn = 10
		img patriotrometro_1, 2, 105
	elseif patriota.niobioLvl = 2 then
		patriota.bulletSpeed = 300
		patriota.bulletSpawn = 8
		img patriotrometro_2, 2, 105
	elseif patriota.niobioLvl = 3 then
		patriota.bulletSpeed = 310
		patriota.bulletSpawn = 6
		img patriotrometro_3, 2, 105
		' avisa por 3 segundos quando chega no maximo
		if iNiobioWarning < 180 then
			iNiobioWarning = iNiobioWarning + 1
			caption(20, 106, "Seu niobio esta", rgba(255, 220, 80))
			caption(14, 116, "no maximo poder!!!", rgba(255, 220, 80))
		endif
	endif

	return patriota
enddef

t = 0
REM play "T120 B6 E6 D#6 E6 F#6 G#3 F#6 G#6 A6 A#6 B3", 0, 0, true

def game(delta)
	if screen = URSAL then
		img fiesp_bg, 0, 0
	elseif screen = CUBA then
		img cuba_bg, 0, 0
	elseif screen = VENEZUELA then
		img venezuela_bg, 0, 0
	elseif screen = CHINA then
		img china_bg, 0, 0
	endif

	patriota = setPatriota(delta, patriota)
	setBullets(delta, patriota)
	setEnemies(delta, patriota)
	setEnemyShots(delta, patriota)
	showStatus(patriota.life)

	if updateWaves() then
		if screen < CHINA then
			screen = screen + 1
			patriota.life = LIFES ' cada fase comeca com todas as vidas
			stage = LEVELSTART
		else
			stage = VICTORY
		endif
	endif

	if patriota.life < 1 then
		stage = GAMEOVER
	endif
enddef

' Tela com o nome da fase e as vidas, por 2 segundos antes de cada fase
tl = 0
def showLevel(delta)
	rectfill 0, 0, 159, 127, rgba(0, 0, 0)
	centered(34, "FASE " + str(screen + 1), rgba(255, 255, 255))
	centered(50, levelName(), rgba(149, 255, 119))
	centered(80, "VIDAS", rgba(255, 255, 255))
	showLifes(patriota.life, 62, 94, 15)
	tl = tl + 1
	if tl > 120 then
		tl = 0
		resetPhase()
		stage = INGAME
	endif
enddef

t = 0
def title(delta)
	rectfill 0, 0, 159, 127, rgba(0, 0, 0)
	c = rgba(50, 205, 50)
	if t mod 60 >= 40 then
		c = rgba(255, 220, 80)
	elseif t mod 60 >= 20 then
		c = rgba(0, 191, 255)
	endif
	text 4, 60, "PATRIOTA ADVENTURES", c
	if t = 120 then
		stage = LEVELSTART
	   ' stage = INSTRUCTION
	endif
	t = t + 1
enddef

tgo = 0
def gameovers(delta)
	img inst_bg, 0, 0
	caption(44, 30, "GAME OVER", rgba(255, 50, 70))
	img brasilolhochorando, 35,50
	
	if tgo > 100 then
		patriota.life = LIFES
		tgo = 0
		stage = LEVELSTART
	endif
	tgo = tgo + 1
enddef

tv = 0
def showVictory(delta)
	rectfill 0, 0, 159, 127, rgba(0, 0, 0)
	centered(44, "VOCE VENCEU!", rgba(149, 255, 119))
	centered(64, "URSAL DERROTADA", rgba(255, 255, 255))
	tv = tv + 1
	if tv > 300 then
		' recomeca do zero
		tv = 0
		patriota.life = LIFES
		patriota.niobioLvl = 0
		iNiobioWarning = 0
		clear(bonuses)
		screen = URSAL
		stage = LEVELSTART
	endif
enddef

ti = 0
def instructions(delta)
	img inst_bg, 0, 0
	img olavao, 50, 50
	caption(60, 105, "Olavo", rgba(255, 255, 255))
	if ti > 1 then
		if ti <= 150 then
			caption(4, 10, "O Brasil precisa", rgba(255, 255, 255))
			caption(4, 20, "de voce!!!", rgba(255, 255, 255))
		elseif ti <= 250 then
			caption(4, 10, "Estamos sendo", rgba(255, 255, 255))
			caption(4, 20, "ameacados pelo", rgba(255, 255, 255))
		    caption(4, 30, "comunismo!!1!!", rgba(255, 255, 255))
		elseif ti <= 350 then
			caption(4, 10, "E a globo", rgba(255, 255, 255))
			caption(4, 20, "so mente!!", rgba(255, 255, 255))
		elseif ti <= 450 then
			caption(0, 10, "Somente o verdadeiro", rgba(255, 255, 255))
			caption(0, 20, "patriota pode trazer", rgba(255, 255, 255))
			caption(0, 30, "a ordem e progresso", rgba(255, 255, 255))
		elseif ti <= 550 then
			caption(0, 10, "ACABE COM OS", rgba(255, 255, 255))
			caption(0, 20, "VERMELHOS DA URSAL!!", rgba(255, 255, 255))
		elseif ti <= 680 then
			stage = LEVELSTART
		endif
	endif
	ti = ti + 1
enddef

update_with(drv, lambda(delta)(
	if stage = INTRO then
		title(delta)
	elseif stage = INSTRUCTION then
		instructions(delta)
	elseif stage = LEVELSTART then
		showLevel(delta)
	elseif stage = INGAME then
		game(delta)
	elseif stage = GAMEOVER then
		gameovers(delta)
	elseif stage = VICTORY then
		showVictory(delta)
	endif
))
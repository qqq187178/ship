local gridw = 64 --格子大小

local config = {
	state = {
		BATTLEFIELD_PAUSE = -2, --暂停
		BATTLEFIELD_SEARCHING_ENEMYS = 0, --战场搜索敌人
		BATTLEFIELD_CAMERA_RESTTING = 1, --战场镜头复位
		BATTLEFIELD_FIGHTING = 2, --战斗中
		BATTLE_FAILED = 3, --战斗失败，主角被击杀
	},
	battlefield_movespeed = 5 * gridw, --战场向左移动速度
	battlefield_recoverspeed = 3 * gridw, --战场恢复速度
	playerfight_pos = ccp(2.75 * gridw, G_SH - 375), --站立攻击位置
	attendant_pos = {
		ccp(2.5 * gridw, G_SH - 375 + 100),
		ccp(2.5 * gridw, G_SH - 375 - 100),
		ccp(1 * gridw, G_SH - 375 + 80),
		ccp(1 * gridw, G_SH - 375),
		ccp(1 * gridw, G_SH - 375 - 80),
	},
	forward_speed = 80, --主角移动速度
	forward_dis = 80, --主角移动距离
	playeratk_area = {3 * gridw, 9 * gridw}, --我方可攻击区域（占5.5格）
	enemyborn_area = {0, 3 * gridw}, --敌方生成区域（屏幕外3格）
	enemyatk_area = {3 * gridw, 4 * gridw}, --敌方攻击区域（占1格）
	gridWidth = gridw,
	--------------------技能相关--------------------
	skillAniTime = {
		[1] = 2.0,
		[2] = 2.0,
		[3] = 1.0,
		[5] = 1.4,
		[6] = 1.4,
		[7] = 28/30,
		[9] = 1.0,
		[10] = 1.0,
		[11] = 0.1,
		[12] = 1.0,
		[13] = 0.8,
		[14] = 1.3,
		[15] = 0.5,
		[16] = 0.5,
		[17] = 1.0,
		[18] = 1.0,
		[19] = 0.5,
		[20] = 0.5,
		[21] = 0.6,
	}
	--------------------技能相关end-----------------
}

return config

--战斗buff的配置
buffEffectCfg=
{
	--name: 名字
	--icon: 带边框的图标
	--icon2: 不带边框的图标
	--伤害
	[99]={id=100,showType=1,key='dmage',name='property_dmage',icon="pro_ship_attack.png",icon2="refiningAtkIcon.png",index=0,iconNew="newAttIcon_dmg.png"},
	[100]={id=100,showType=1,key='dmg',name='property_dmg',icon="pro_ship_attack.png",icon2="refiningAtkIcon.png",index=1,iconNew="newAttIcon_dmg.png"},
	[102]={id=102,showType=1,key='accuracy',name='property_accuracy',icon="skill_01.png",icon2="buffIcon102.png",index=5,iconNew="newAttIcon_accuracy.png"},
	[103]={id=103,showType=1,key='evade',name='property_evade',icon="skill_02.png",icon2="buffIcon103.png",index=6,iconNew="newAttIcon_evade.png"},
	--104到107是两两相同的, 历史遗留问题, 用哪个都可以
	[104]={id=104,showType=1,key='crit',name='property_crit',icon="skill_03.png",icon2="buffIcon104.png",index=7,iconNew="newAttIcon_crit.png"},
	[105]={id=105,showType=1,key='anticrit',name='property_anticrit',icon="skill_04.png",icon2="buffIcon105.png",index=9,iconNew="newAttIcon_anticrit.png"},
	[106]={id=106,showType=1,key='crit',name='property_crit',icon="skill_03.png",icon2="buffIcon104.png",index=8,iconNew="newAttIcon_crit.png"},
	[107]={id=107,showType=1,key='anticrit',name='property_anticrit',icon="skill_04.png",icon2="buffIcon105.png",index=10,iconNew="newAttIcon_anticrit.png"},
	[108]={id=108,showType=1,key='maxhp',name='property_maxhp',icon="pro_ship_life.png",icon2="refiningLifeIcon.png",index=2,iconNew="newAttIcon_maxhp.png"},
	[109]={id=109,showType=1,key='dmg_reduce',name='property_dmg_reduce',icon="skill_109.png",icon2="skill_109.png",index=13},
	[110]={id=110,showType=1,key='critDmg',name='property_critDmg',icon="skill_110.png",icon2="buffIcon110.png",index=11,iconNew="newAttIcon_critDmg.png"},
	[111]={id=111,showType=1,key='decritDmg',name='property_decritDmg',icon="skill_111.png",icon2="buffIcon111.png",index=12,iconNew="newAttIcon_decritDmg.png"},
	[201]={id=201,showType=0,key='armor',name='property_armor',icon="attributeArmor.png",icon2="refiningDefIcon.png",index=3,iconNew="newAttIcon_armor.png"},
	[202]={id=202,showType=0,key='arp',name='property_arp',icon="attributeARP.png",icon2="refiningPenIcon.png",index=4,iconNew="newAttIcon_arp.png"},

	[200]={id=200,showType=1,key='produceUp',name='property_produceUp'},	-- 生产加速
	[211]={id=211,showType=1,key='tankAdd',name='property_tankAdd'},	-- 对坦克伤害加成
	[212]={id=212,showType=1,key='jianjicheAdd',name='property_jianjicheAdd'},	-- 对歼击车伤害加成
	[213]={id=213,showType=1,key='huopaoAdd',name='property_huopaoAdd'},	-- 对自行火炮伤害加成
	[214]={id=214,showType=1,key='huojiancheAdd',name='property_huojiancheAdd'},	-- 对火箭车伤害加成
	[221]={id=221,showType=1,key='tankSub',name='property_tankSub'},	-- 减少受到坦克伤害
	[222]={id=222,showType=1,key='jianjicheSub',name='property_jianjicheSub'},	-- 减少受到歼击车伤害
	[223]={id=223,showType=1,key='huopaoSub',name='property_huopaoSub'},	-- 减少受到自行火炮伤害
	[224]={id=224,showType=1,key='huojiancheSub',name='property_huojiancheSub'},	-- 减少受到火箭车伤害
	
    --增加先手值
	[225]={id=225,showType=0,key='first',name='property_first',icon="buffIcon_firstValue.png",index=14},
	--增加带兵量
	[226]={id=226,showType=0,key='add',name='property_add',icon="buffIcon_troopAdd.png",index=15},

	--301占坑，指挥官技能计算战力使用

	--以下是成长相关buff
	--行军加速
	[302]={id=302,showType=1,key='moveSpeed',name='property_moveSpeed',icon="buffIcon_moveSpeed.png",index=302},
	--采集加速
	[303]={id=303,showType=1,key='colloctSpeed',name='property_colloctSpeed',icon="buffIcon_colloctSpeed.png",index=303},
	--资源生产速度提升
	[304]={id=304,showType=1,key='madeSpeed',name='property_madeSpeed',index=304},
	--科研加速
	[305]={id=305,showType=1,key='studySpeed',name='property_studySpeed',index=305},
	--加速建筑速度
	[306]={id=306,showType=1,key='buildSpeed',name='property_buildSpeed',index=306},
	--增加载重
	[307]={id=307,showType=1,key='capacityBonus',name='property_capacityBonus',index=307},
	--增加异星资源采集上限
	[308]={id=308,showType=1,key='alienCollectLimit',name='property_alienCollectLimit',index=308},
	--造船厂造船速度提升
	[309]={id=309,showType=1,key='madeShipSpeed',name='property_madeShipSpeed',index=309},
	--飞艇天赋技能等级提升
	[310]={id=310,showType=1,key='talentSkill',name='property_talentSkill',index=310},
	--飞艇科技伤害提升
	[311]={id=311,showType=1,key='techDmg',name='property_techDmg',index=311},
	--飞艇武器技能等级提升
	[312]={id=312,showType=1,key='skill',name='property_skill',index=312},
	--飞艇全体守护科技效果提升
	[313]={id=313,showType=1,key='techDmgReduce',name='property_techDmgReduce',index=313},
	
	--将领基础属性提升（目前只有将领技能用到，其他系统若要使用，请询问程序是否支持）
	[401]={id=401,showType=1,key='heroAttr',name='property_heroAttr',index=401},
	
	--属性提升上限
	[501]={id=501,showType=1,key='max_value',name='property_max_value',index=501},

	--受到spType1类型机甲伤害减免
	[601]={id=601,showType=1,key='mechaReduce_1',name='property_mechaReduce_1',index=601},
	--受到spType2类型机甲伤害减免
	[602]={id=602,showType=1,key='mechaReduce_2',name='property_mechaReduce_2',index=602},
	--受到spType3类型机甲伤害减免
	[603]={id=603,showType=1,key='mechaReduce_3',name='property_mechaReduce_3',index=603},
	--受到spType4类型机甲伤害减免
	[604]={id=604,showType=1,key='mechaReduce_4',name='property_mechaReduce_4',index=604},
	--受到spType5类型机甲伤害减免
	[605]={id=605,showType=1,key='mechaReduce_5',name='property_mechaReduce_5',index=605},
	
	[998]={id=998,showType=1,key='hpTotal',name='property_hpTotal',icon="skill_01.png",icon2="buffIcon102.png"},	-- 战斗内血量计算为总血量修正，名称标识为“总血量”
	[999]={id=999,showType=1,key='dmgIndirect',name='property_dmgIndirect',icon="pro_ship_attack.png",icon2="refiningAtkIcon.png"},	-- 战斗内攻击计算为总攻击修正，名称标识为“伤害”
}

buffKeyMatchCodeCfg={
	dmage=99,
	dmg=100,
	accuracy=102,
	evade=103,
	crit=104,
	anticrit=105,
	crit=106,
	anticrit=107,
	maxhp=108,
	dmg_reduce=109,
	critDmg=110,
	decritDmg=111,
	armor=201,
	arp=202,
	produceUp=200,
	tankAdd=211,
	jianjicheAdd=212,
	huopaoAdd==213,
	huojiancheAdd=214,
	tankSub=221,
	jianjicheSub=222,
	huopaoSub=223,
	huojiancheSub=224,
	first=225,
	add=226,
	moveSpeed=302,
	colloctSpeed=303,
	madeSpeed=304,
	studySpeed=305,
	buildSpeed=306,
	capacityBonus=307,
	alienCollectLimit=308,
	madeShipSpeed=309,
	talentSkill=310,
	techDmg=311,
	skill=312,
	techDmgReduce=313,
	mechaReduce_1=601,
	mechaReduce_2=602,
	mechaReduce_3=603,
	mechaReduce_4=604,
	mechaReduce_5=605,
}
--当一堆buff同时出现的时候的排序
buffOrderCfg={100,108,201,202,102,103,104,106,105,107,110,111}
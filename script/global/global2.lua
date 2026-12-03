
------------------ 定义全局变量 ------------------

G_killRace_battleType = 10 -- 夺海奇兵的战斗类型,用于battleScene
G_warDirector_battleType = 11 -- 战争指挥部试炼挑战的战斗类型,用于battleScene
G_defenceEnemy_battleType = 12 -- 抵抗叛军战斗类型，用于battleScene
G_RescueOperation_battleType = 13 --营救行动战斗类型 用于battleScene
------------------ 定义岛屿类型 ------------------

-- 101 异星怪兽
G_landType_alienMoster = 101
G_landType_fireLand = 102
G_landType_omegaTeam = 103 -- 欧米伽小队
G_landType_infoStation_t1 = 104 -- 卫星情报站 独立战斗（小怪）
G_landType_infoStation_t2 = 105 -- 卫星情报站 宝藏
G_landType_infoStation_t3 = 106 -- 卫星情报站 集结
G_landType_infoStation_t4 = 107 -- 卫星情报站 活动小怪
G_landType_acYlc_t1 = 108 -- 幽灵船活动 小怪
G_landType_acYlc_t2 = 109 -- 幽灵船活动 探宝
G_landType_acYlc_t3 = 110 -- 幽灵船活动 集结
G_landType_acYlbd = 111 -- 银龙部队
G_landType_YbtzMonster = 112 -- 佣兵挑战小怪
G_landType_YbtzBoss = 113 -- 佣兵挑战Boss
G_landType_acYxcb = 114 -- 元宵城堡
-- 1-6=白绿蓝紫橙红
G_iconBkg_new_tb={"iconBg_gray.png", "iconBg_green.png", "iconBg_blue.png", "iconBg_purple.png", "iconBg_orange.png", "iconBg_red.png"}

------------------------------------------------

G_AccessoryColorTb = {G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange,G_ColorRedFlower,G_PropertyColor25}

-- 异星宝石名字color对应颜色
G_alienStoneColorTb = { G_ColorEquipGreen,G_ColorRedFlower,G_ColorYellowTask,G_ColorEquipBlue,G_ColorEquipOrange,G_ColorEquipPurple}

GM_UidCfg = {}

G_tenderPropColor = {ccc3(168,168,168),ccc3(255,255,255),ccc3(103,237,113),ccc3(97,219,183),ccc3(77,192,255),ccc3(58,230,255),ccc3(177,105,243),ccc3(255,102,217),ccc3(244,135,57),ccc3(244,202,57),ccc3(255,2,2)}
G_td2=1

G_newGuideFontColor = ccc3(215, 184, 116)
G_newGoldColor = ccc3(233,206,150)
G_newGuideFontColor2 = ccc3(243, 231, 214)
G_newColorBlue1 = ccc3(163, 187, 214) -- 淡蓝色
G_newColorGray = ccc3(181,181,181) -- 浅灰色（发暗处理）
G_newYellowColor=ccc3(229,214,113) -- 亮黄色
G_acDateColor1 = ccc3(176,255,255) -- 活动时间淡蓝色
G_acDateColor2 = ccc3(239,217,95) -- 活动领奖时间淡黄色

G_LhljShipNumFontSrc = "public/acLhlj/lhljNum.fnt"
G_LhljBattleDmgFontSrc = "public/acLhlj/ac_lhlj_num_bj.fnt"
G_LhljBattleRedFontSrc = "public/acLhlj/ac_lhlj_num_pt.fnt"
G_LhljBattleBlockFontSrc = "public/acLhlj/ac_lhlj_num_gd.fnt"

G_formatPropUseCommon = {
	seawar = 1, -- 海域争霸模块道具
	yhzc = 1, -- 远海侦查活动道具
	sjhx2 = 1,
	hstqd = 1, -- 回收特遣队活动道具
	zbbk = 1, -- 装扮宝库活动道具
	jynd = 1, -- 吉运扭蛋抽奖道具
	xrdz = 1,
	xygj = 1, -- 携友共进
	tycj = 1, -- 汤圆抽奖
	szrh = 1, -- 数字融合
	smda = 1, -- 神秘档案
	shcj = 1, -- 深海采集
	xycg = 1, -- 幸运采购
	xzzz = 1, -- 旋转指针
	zjbp = 1, -- 传记比拼
	jjjg = 1, -- 集结进攻
	etjtb = 1,-- 儿童节活动
	jsct = 1,
	jhzz = 1, -- 军火转赠
	yjqx = 1,
	crazytank = 1,
	xwlk = 1,
	xplr = 1, -- 芯片录入
	ylc = 1,
	nb = 1,
	qmngy = 1, -- qmngy活动道具
	hdsg = 1, -- 海钓时光
	hpxj = 1, -- 火炮行军
	hymz = 1, -- 鸿运满载
	yxcb = 1, -- 元宵城堡
	twld = 1, -- 天外来敌
	jtyf = 1, -- 军团研发
}

-- 一个道具品质和道具闪光特效图片名的映射 （1,2,3,4,5,6 --> 灰、绿、蓝、紫、橙、红）
G_flickerTb={"iconFNew_gray", "iconFNew_green", "iconFNew_blue", "iconFNew_purple", "iconFNew_orange", "iconFNew_red"}

-- 舰队所有属性的键值映射（通过dmg找到100）
G_buffKeyMap = {
	dmg=100,
	accuracy=102,
	evade=103,
	crit=104,
	anticrit=105,
	crit=106,
	anticrit=107,
	maxhp=108,
	hp=108,
	dmg_reduce=109,
	critDmg=110,
	decritDmg=111,
	armor=201,
	arp=202,
	produceUp=200,
	tankAdd=211,
	jianjicheAdd=212,
	huopaoAdd=213,
	huojiancheAdd=214,
	tankSub=221,
	jianjicheSub=222,
	huopaoSub=223,
	huojiancheSub=224,
 
    max_value=501,

	dmgIndirect=999,
	hpTotal=998,

	heroAttr=401,
}
G_iphone4 = 1 --iphone4分辨率
G_iphone5 = 2 --iphone5分辨率
G_iphoneX = 3 --iphoneX分辨率

-- 船级对应的颜色idx
G_shipColorMap={[1]=1,[2]=2,[3]=3,[4]=4,[5]=5,[5.5]=6,[6]=7,[6.5]=8,[7]=9,[7.5]=10,}

G_ColorGray2=ccc3(182,182,182)
G_ColorRed2=ccc3(255,86,68)

--战术信息更改提示（1：内容未查看添加提示图标 0：内容已查看）  下标对应大战（1军团 2区域战 3军团跨服战 4怒海争锋）
G_warTactics={}
G_editTroopsBgHeight = 480
------------------ 定义全局变量 ------------------

-- 隐藏所有commonDialog
function G_hideAllCommonDialog(exceptSelf)
	for k,v in pairs(base.commonDialogOpened_WeakTb) do
		if v and v~=exceptSelf and v.setDisplay then
		  	v:setDisplay(false)
			
			-- if v.hideTime then
			-- 	v.hideTime = v.hideTime + 1
			-- end
		end
    end
    G_hideAllDialogFlag = true -- 标记已经隐藏所有dialog
end

-- 显示所有commonDialog
function G_displayAllCommonDialog()
	if G_hideAllDialogFlag==true then
		for k,v in pairs(base.commonDialogOpened_WeakTb) do
			if v and v.setDisplay then
			  	v:setDisplay(true)

				-- if v.hideTime then
				-- 	if v.hideTime <= 1 then
				-- 		v:setDisplay(true)
				-- 	end
				-- 	v.hideTime = v.hideTime - 1
				-- else
				-- 	v:setDisplay(true)
				-- end
			end
		end
		G_hideAllDialogFlag = nil -- 取消标记
	end
end

function G_getTroopNumForSelectFleetDialog(tType)
	if tType==G_warDirector_fleetType then
		return warDirectorVoApi:getChallengeTroopNum()
	else
		return nil
	end
end

function G_fixFleetTroopNum(tType,fleetTb)
	local troopNum = G_getTroopNumForSelectFleetDialog(tType)
	if troopNum then
		for k,v in pairs(fleetTb) do
			if fleetTb[k][2] then
				fleetTb[k][2] = math.min(fleetTb[k][2],troopNum)
			end
		end
	end
	return fleetTb
end

-- 通用选择舰队的小面板
-- tType：战场类型
-- keyTb：存储舰队key的顺序table，用于显示舰队
-- shipTb：键值对table（乱序），key={拥有数量，待修理数量}
-- defaultNum：默认选择数量
-- troopNum：最大选择数量
function G_showSelectFleetDialog(tType,layerNum,callback,keyTb,shipTb,troopNum,paramTb)
	local function showDialog()
		require "luascript/script/componet/selectFleetSmallDialog"
		local sd=selectFleetSmallDialog:new()
		local params = {}
		params.layerNum = layerNum
	    params.callBack = callback
	    params.troopNum = troopNum or playerVoApi:getTotalTroops(tType)
		if paramTb and paramTb.workHeroId then
			local addFlag, addNum = heroVoApi:isHeroHasAddTroopsSkill(paramTb.workHeroId)
			if addFlag == true and addNum > 0 then
				params.troopNum = params.troopNum + addNum
			end
		end
	    if keyTb and shipTb then
	    	params.keyTable = keyTb
		    params.shipTb = shipTb
	    else
		    if tType == 1 then
		        params.keyTable, params.shipTb = tankVoApi:getAllTanksInByType(3)
		    elseif tType == 2 then
		        params.keyTable, params.shipTb = tankVoApi:getAllTanksInByType(1)
		    elseif tType == 3 then
		        params.keyTable, params.shipTb = tankVoApi:getAllTanksInByType(2)
		    elseif tType == 11 then
		        params.keyTable, params.shipTb = tankVoApi:getAllTanksInByType(11)
		    else
		        params.keyTable, params.shipTb = tankVoApi:getAllTanksInByType(tType)
		    end
		end
		sd:init(params)
	end
	if eliteShipVoApi:isOpen()==true and eliteShipVoApi:checkInit()==false then
		eliteShipVoApi:refreshData(showDialog)
	else
		showDialog()
	end
end

-- table逆序，只支持顺序table
function G_reverseTable(tab)
	local tmp = {}  
    for i = 1, #tab do
        local key = #tab
        tmp[i] = table.remove(tab)  
    end  
    return tmp 
end

--添加红点数量提示
function G_addNumTip(parent,pos,visible,num,scale)
	if parent==nil then
		return
	end
	local size=25
	local width=36
	local height=36
	local num=num or 0
	local isVisible=visible or false
	local scale=scale or 1
	local numLb=GetTTFLabel(num,size)
	numLb:setTag(11)
    local rect=CCRect(17,17,1,1)
    local function touchClick()
    end
    local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",rect,touchClick)
	if numLb:getContentSize().width+10>width then
		width=numLb:getContentSize().width+10
	end
    numBg:setContentSize(CCSizeMake(width,height))
	numBg:ignoreAnchorPointForPosition(false)
	numBg:setAnchorPoint(CCPointMake(1,0.5))
    numBg:setPosition(pos)
    numBg:addChild(numLb,1)
	numBg:setTag(10)
	numBg:setVisible(isVisible)
	numLb:setPosition(getCenterPoint(numBg))
	numBg:setScale(scale)
    parent:addChild(numBg)
end

--更新红点数量提示
function G_refreshNumTip(parent,visible,num)
	if parent==nil then
		return
	end
    local tipSp=parent:getChildByTag(10)
    if tipSp~=nil then
		if tipSp:isVisible()~=visible then
	        tipSp:setVisible(visible)
		end
		if tipSp:isVisible()==true then
			local numLb=tolua.cast(tipSp:getChildByTag(11),"CCLabelTTF")
		    if numLb~=nil then
				if num and numLb:getString()~=tostring(num) then
					numLb:setString(num)
					local width=36
					if numLb:getContentSize().width+10>width then
						width=numLb:getContentSize().width+10
					end
					tipSp:setContentSize(CCSizeMake(width,36))
					numLb:setPosition(getCenterPoint(tipSp))
				end
		    end
		end
    end
end

--移除红点数量提示
function G_removeNumTip(parent)
	if parent then
    	local tipSp=parent:getChildByTag(10)
    	if tipSp then
    		tipSp:removeFromParentAndCleanup(true)
    		tipSp=nil
    	end
	end
end

function G_getIsMustHttps(url)
    if G_isMustHttps==nil then
        local tmpTb={}
        tmpTb["action"]="isMustHttps"
        local cjson=G_Json.encode(tmpTb)
        local ret=G_accessCPlusFunction(cjson)
        if ret then
            G_isMustHttps=ret
        end
    end
    if G_isMustHttps=="1" then
        if string.find(url,"http://")~=nil and string.find(url,"https://")==nil then
            url=string.gsub(url,"http://","https://")
        end
    end
    return tostring(url);
end

function G_isShowThirdPayBtn()
    if base.thirdPay~=1 then
        do return false end
    end
    if playerVoApi:getBuygems()==0 then
        do return false end
    end
    if base.thirdPayLimit and type(base.thirdPayLimit)=="table" and SizeOfTable(base.thirdPayLimit)>0 then
        if base.thirdPayLimit.level and tonumber(playerVoApi:getPlayerLevel())<tonumber(base.thirdPayLimit.level) then
             do return false end
        end
        if base.thirdPayLimit.level and tonumber(playerVoApi:getVipLevel())<tonumber(base.thirdPayLimit.vip) then
            do return false end
        end
        if base.thirdPayLimit.time and base.thirdPayLimit.time.st and base.thirdPayLimit.time.st>=0 and base.thirdPayLimit.time.et and base.thirdPayLimit.time.et>=0 and (base.serverTime>base.thirdPayLimit.time.et or base.serverTime<base.thirdPayLimit.time.st) then
            do return false end
        end
    end
    return true
end

function G_removeFlicker2(parentBg)
	if parentBg~=nil then
        local temSp=tolua.cast(parentBg,"CCNode")
        local metalSp=nil;
        if temSp~=nil then
        	for i=1,3 do
        		metalSp=tolua.cast(temSp:getChildByTag(10101+i),"CCSprite")
        		if metalSp ~= nil then
		            metalSp:removeFromParentAndCleanup(true)
		            metalSp = nil
		            -- do break end
		        end
        	end
        end
	end
end

---新增加三种颜色的flicker
function G_addRectFlicker2(parentBg,scaleX,scaleY,flickerIdx,picName,flickerPos,lnum)--picName flickerIdx: 黄色 y 1  蓝色 3   紫色 p 2
    if parentBg then
    	if flickerIdx==3 then
    		picName="b"
    	elseif flickerIdx==2 then
    		picName="p"
		elseif flickerIdx==1 then
			picName="y"
        else
            do return end
		end
        local m_iconScaleX,m_iconScaleY=scaleX,scaleY
        local pzFrameName=picName.."Flicker_1.png"
        local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=1,9 do
            local nameStr=picName.."Flicker_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        metalSp:setAnchorPoint(ccp(0.5,0.5))
        if m_iconScaleX~=nil then
            metalSp:setScaleX(m_iconScaleX)
        end
        if m_iconScaleY~=nil then
            metalSp:setScaleY(m_iconScaleY)
        end
        if flickerPos then
        	metalSp:setPosition(flickerPos)
        else
        	metalSp:setPosition(ccp(parentBg:getContentSize().width/2,parentBg:getContentSize().height/2))
        end
        metalSp:setTag(10101+flickerIdx)
        if lnum==nil then
            lnum=5
        end
        parentBg:addChild(metalSp,lnum)
        local repeatForever=CCRepeatForever:create(animate)
        metalSp:runAction(repeatForever)
        return metalSp
    end
end

---新增加6种颜色的flicker
-- color =（1,2,3,4,5,6 --> 灰、绿、蓝、紫、橙、红）
function G_addRectFlicker3(parent,color,width,height,pos,childNum)
    if parent then
    	local flickerPic = G_flickerTb[color]
    	local tPos = pos or ccp(parent:getContentSize().width/2,parent:getContentSize().height/2)
    	local tScaleX, tScaleY = 1, 1
    	if width then
    		tScaleX = width / 100
    	end
    	if height then
    		tScaleY = height / 100
    	end
        local sp = G_addOneEff(parent, tPos, 10, flickerPic, {delay = 0.1, childNum=childNum or 5, scaleX=tScaleX, scaleY=tScaleY, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        return sp
    end
end

-- 显示战斗力变化动画 (新的)
--oldNum：旧战斗力
--newNum：新战斗力
--checkLess：是否放弃判断新战力大于旧战力，此参数为true则不需要判断，也显示降低战斗力动画,正常情况此参数为nil
function G_showNumberChange(oldNum,newNum,checkLess,paramTb)
    if oldNum and newNum then
    	-- 先移除之前的战斗力动画，否则会报错
        for k,v in pairs(G_SmallDialogDialogTb) do
            if v and v.type=="powerchangeeffect" and v.close then
                v:close()
            end
        end
        local oldpower=tonumber(oldNum)
        local newpower=tonumber(newNum)
        if checkLess==nil and newpower<=oldpower then
        	do return end
        end
        local function onShowPowerChange()
        	if smallDialog then
	            smallDialog:showPowerChangeEffect(oldpower,newpower,nil,nil,paramTb)
            end
        end
        local callFunc=CCCallFunc:create(onShowPowerChange)
        local delay=CCDelayTime:create(0.5)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        sceneGame:runAction(seq)
    end
end

--alignType 1：左对齐，pos第一个位置；2：居中，pos中点位置；3：右对齐
--space 图间距；num 图数量
function G_getIconSequencePosx(alignType,space,pos,num)
	local posTb={}
	for i=1,num do
		local px
		if alignType==1 then
			px=pos+(i-1)*space
		elseif alignType==2 then
			px=pos-((num-1)/2)*space+(i-1)*space
		elseif alignType==3 then
			px=pos-(i-1)*space
		end
		table.insert(posTb,px)
	end
	return posTb
end

function G_setchildPosX(parent,child1,child2)
    local pwidth=parent:getContentSize().width/2
    local width1=child1:getContentSize().width*child1:getScaleX()
    local width2=child2:getContentSize().width*child2:getScaleX()
    child1:setPositionX(pwidth-width2/2)
    child2:setPositionX(pwidth+width1/2)
end

function G_closeAllCommonDialog()
	if base and base.commonDialogOpened_WeakTb then
		for k,v in pairs(base.commonDialogOpened_WeakTb) do
		    local dialog = base.commonDialogOpened_WeakTb[k]
		    if dialog ~= nil then
		        dialog:close()
		    end
		end
	end
end

function G_closeAllSmallDialog()
	if G_SmallDialogDialogTb and (SizeOfTable(G_SmallDialogDialogTb))>0 then
		for k,v in pairs(G_SmallDialogDialogTb) do
			local sd = G_SmallDialogDialogTb[k]
            if sd and sd.close then
                sd:close()
            end
        end
    end
end

function G_SDKPTTracker(flag,step)
	--flag 1 登陆 98 新手引导 99 在线
	if step==nil then
		step=""
	end
	local tmpTb={}
    tmpTb["action"]="customAction"
    tmpTb["parms"]={}
    tmpTb["parms"]["type"]="3"
    tmpTb["parms"]["todo"]="SDKPTTracker"
    tmpTb["parms"]["flag"]=flag
    if G_curPlatName() =="9003001" then
        local thetmpTb={}
        thetmpTb["action"]="getChannel"
        local thecjson=G_Json.encode(thetmpTb)
        local thechannelid = G_accessCPlusFunction(thecjson)
        local mainChannelID=Split(thechannelid,"_")[1]

        if platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]~=nil then
            tmpTb["parms"]["appid"]=tostring(platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID])
        end
    else
        if platCfg.platCfgAppid[G_curPlatName()]~=nil then
            tmpTb["parms"]["appid"]=tostring(platCfg.platCfgAppid[G_curPlatName()])
        end
    end
    tmpTb["parms"]["step"]=tostring(step)
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

--isForFun 是否功能相关的
function G_getShenHeAward(key,isForFun)
	local cfg={}
    if isForFun == true then
        cfg = base.harmoneyFuncCfg
		return cfg[key] or cfg["default"]
    else
         cfg=base.harmoneyCfg
   		 local reward = cfg["default"].reward
   		 if cfg[key] and cfg[key].reward then
       		 reward=cfg[key].reward
   		 end
   		 return reward
    end
    return cfg
end
function G_getShenHeAward_special(key)
    local cfg=base.harmoneyCfg
    local reward=cfg["default"].reward
    if cfg[key] and cfg[key].spreward then
        reward=FormatItem(cfg[key].spreward)[1]
    end
    return reward
end

function G_getStartStatus()
local startStatus=CCUserDefault:sharedUserDefault():getStringForKey("current-version-code")
    return startStatus
end

--跳转到指定分享页面
function G_goToShareDialog(player,share,layerNum)
	if share then
		local stype=share.stype
		--坦克这里做了分享整合，舰队目前只有展示成就系统分享界面用到
		if stype==6 then --成就系统信息分享
			achievementVoApi:showAchievementShareDialog(share,player.uid,layerNum)
		end
	end
end

G_shareTime=0 --分享时的时间，判断是否分享过于频繁使用

function G_checkShare() --判断是否可以分享
    if G_shareTime~=0 and base.serverTime-G_shareTime<=10 then --10分钟内视为频繁分享 600
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dailyNews_share_prompth"),28)
        return false
    end
    return true
end

function G_syncShareTime() --同步分享时间
	G_shareTime=base.serverTime
end

--share：要分享的数据，message：聊天文本，tipstr分享成功的提示，callback分享成功后的回调，params预留的发送数据
function G_shareHandler(share,message,tipStr,layerNum,callback,params)
	local function shareHandler(tag,object)
		local channelType=tag or 1
    	local sender=playerVoApi:getUid()
    	local senderName=playerVoApi:getPlayerName()
    	local aid=playerVoApi:getPlayerAid()
    	if message==nil then
    		message=""
    	end
    	local chatData=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
    	if params then
    		base.lastSendTime=base.serverTime 
    		chatData.params = params -- 模块其他参数，用于处理特殊逻辑
    	else
		    base.lastSendTime=base.serverTime    
    	    chatData["report"]=share
    	    chatData["brType"]=16
    	end
    	if channelType==1 then
	        chatVoApi:sendChatMessage(1,sender,senderName,0,"",chatData)
	    elseif aid then
	        chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",chatData)
	    end
	    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
	    if callback then
	    	callback()
	    end
	    G_syncShareTime()
    end
    if G_checkShare()==false then --10秒内视为频繁分享
    	do return end
    end
    local hasAlliance=allianceVoApi:isHasAlliance()
    if hasAlliance==false then
      shareHandler(1)
    else
      allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0,0,400,350),CCRect(168,86,10,10),true,layerNum,shareHandler)
    end
end

function G_http_build_query(tb,prefix)
    local t = {}
    local prefix = prefix or "&"
    for k,v in pairs(tb) do
        table.insert(t,tostring(k) .. "=" .. tostring(v))
    end
    return tostring(table.concat(t,prefix))
end
--上下两行文字的高按钮
function G_getShenHe_btn1(btnType,lab1,lab2,cost,handler)
    require "luascript/script/global/shenHeBtn1"
    local btn=shenHeBtn1:new()
    btn:init(btnType,lab1,lab2,cost,handler)
    return btn
end
--普通按钮
function G_getShenHe_btn2(btnType,lab1,cost,handler)
    require "luascript/script/global/shenHeBtn2"
    local btn=shenHeBtn2:new()
    btn:init(btnType,lab1,cost,handler)
    return btn
end

function G_getEditLabScale()
	local winSize=CCEGLView:sharedOpenGLView():getFrameSize()
	local xScale=winSize.width/640
    local yScale=winSize.height/960
    local is3x= (winSize.width==1242 and winSize.height==2208)
    local is3x_3k= (G_Version>=26 and G_curPlatName()=="9002002")
    local is3x_de= (G_Version>=13 and G_curPlatName()=="9005001")
	if is3x and (is3x_3k or is3x_de) then
		return 1.35,1.35
	elseif G_isIphoneX() == true then
		return 1.35,1.35
	end
	return xScale,yScale
end
--获取url
function G_getGameURL()
    local getDeepLinkUrl
    if G_curPlatName()=="9005001" then
        local tmpTb={}
        tmpTb["action"]="getDeepLinkUrl"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        getDeepLinkUrl=G_accessCPlusFunction(cjson)
        if getDeepLinkUrl and getDeepLinkUrl~="" then
        	getDeepLinkUrl='{"area":'..getDeepLinkUrl..'}'
        end
    elseif G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="getDeepServerID"
        local cjson=G_Json.encode(tmpTb)
        getDeepLinkUrl=G_accessCPlusFunction(cjson)
    end
    return getDeepLinkUrl
end

function G_getGameURL_SelectServerId()

	local function getServerName(deepId)
		local cfg = serverCfg.allserver[G_country]
		--合服前的id
		for k,v in pairs(cfg) do
			if tonumber(v.oldzoneid) and tonumber(v.oldzoneid)==tonumber(deepId) then
				return v.name
			end
		end
		for k,v in pairs(cfg) do
			if tonumber(v.oldzoneid)==0 and tonumber(v.zoneid)==tonumber(deepId) then
				return v.name
			end
		end
		return ""
	end

	local curServerName=nil
	local deepUrl=G_getGameURL()
    if deepUrl and deepUrl~="" then
    	local deepId = -1
        deviceHelper:luaPrint("deepUrl=========*******"..tostring(deepUrl))
        local urlParamTb=G_Json.decode(deepUrl)
       -- urlParamTb={area=603,aa="gg"}
        if urlParamTb and urlParamTb.area then
            deepId=tonumber(urlParamTb.area)
            deviceHelper:luaPrint("deepId=========*******"..tostring(deepId))
            if deepId>0 then
                local serverName=getServerName(deepId)
                if serverCfg.allserver and serverCfg.allserver[G_country] and serverName~="" then
                    curServerName=G_country..","..serverName
                else
                    G_getServerCfgFromHttp(true)
                    if serverCfg.allserver and serverCfg.allserver[G_country] then
                        if getServerName(deepId)~="" then
                            curServerName=G_country..","..getServerName(deepId)
                        end
                    end
                end
            end
        end
    end
    return curServerName
end

--获取用户年龄
function G_getUserAge()
    local userAge
    if G_curPlatName()=="9001001" and G_Version>=24 then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="getUserAge"
        local cjson=G_Json.encode(tmpTb)
        userAge=G_accessCPlusFunction(cjson)
        deviceHelper:luaPrint("userAge..."..userAge)
    elseif (G_curPlatName()=="9002002" and G_Version>=31) or G_curPlatName()=="0" then
        local tmpTb={}
        tmpTb["action"]="getUserAge"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        userAge=G_accessCPlusFunction(cjson)
        print("userAge:",userAge)
    end

    return userAge
end

--实名认证界面
function G_setRealName()
    if G_curPlatName()=="9001001" and G_Version>=24 then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="showPersonView"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
        deviceHelper:luaPrint("showPersonView...")
    elseif (G_curPlatName()=="9002002" and G_Version>=31) or G_curPlatName()=="0" then
        local tmpTb={}
        tmpTb["action"]="setRealName"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
        print("setRealName。。。")
    end

    return userAge
end

--添加显示道具的详细信息（放大镜效果）pId 道具ID
function G_showPropDetail(pId,btnTb,isShowFun,layerNum)
	local prop=propCfg[pId]
	local isShow=prop.isShow
    if isShow and isShow==1 then
		local function  showDisplayDialog()
		    if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end
		    if isShowFun then
		        local show = isShowFun()
		        if show ~= true then
		      	    do
		      	        return
		      	    end
		        end
		    end
		    PlayEffect(audioCfg.mouseClick)

			local sbReward = G_rewardFromPropCfg(pId)
			local titleStr=getlocal(prop.name)
			local desStr
			local random = prop.isRandom
			if random and random==1 then
			desStr=getlocal("database_des1")
			elseif random and random==0 then
			desStr=getlocal("database_des2")
			else
			desStr=getlocal("database_des3")
			end
			bagVoApi:showPropDisplaySmallDialog(layerNum,sbReward,titleStr,desStr,btnTb)
		end
		local touchSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)

		local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
		fangdajinSp:setAnchorPoint(ccp(1,0))
		fangdajinSp:setPosition(touchSp:getContentSize().width-5,5)
		touchSp:addChild(fangdajinSp,2)
		touchSp:setOpacity(0)
		return touchSp
    end
    return nil
end

--添加显示道具的详细信息（放大镜效果）pId 道具ID
function G_showPropDetail2(pId,icon,btnTb,isShowFun,layerNum,numTag,isShowFangdajing,pType,priority)
	if btnTb==nil then
		btnTb={{name=getlocal("confirm"),tag=tonumber(pId),callback=function()end}}
	end
	if pType and pType~="p" then
		return
	end
	if(propCfg[pId]==nil)then
		return
	end
	local prop=propCfg[pId]
	local isShow=prop.isShow
    if isShow and isShow==1 then
		local function  showDisplayDialog()
			-- print(1111)
		    if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end
		    if isShowFun then
		        local show = isShowFun()
		        if show ~= true then
		      	    do
		      	        return
		      	    end
		        end
		    end
		    PlayEffect(audioCfg.mouseClick)

			local sbReward = G_rewardFromPropCfg(pId)
			local titleStr=getlocal(prop.name)
			local desStr
			local random = prop.isRandom
			local isNewRandom = prop.isNewRandom
			if isNewRandom and isNewRandom == 1 then
			desStr=getlocal("database_des1")
			elseif random and random==1 then
			desStr=getlocal("database_des1")
			elseif random and random==0 then
			desStr=getlocal("database_des2")
			else
			desStr=getlocal("database_des3")
			end
			bagVoApi:showPropDisplaySmallDialog(layerNum+1,sbReward,titleStr,desStr,btnTb)
		end
		local touchSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
		touchSp:setOpacity(0)
		if(isShowFangdajing and isShowFangdajing==0)then
		elseif isShowFangdajing==-326 then
			touchSp:setOpacity(0)
		else
			local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
			fangdajinSp:setAnchorPoint(ccp(1,0))
			fangdajinSp:setPosition(touchSp:getContentSize().width-5,5)
			touchSp:addChild(fangdajinSp,2)
			
			if numTag~=nil then
				tolua.cast(icon:getChildByTag(numTag),"CCLabelTTF"):setString("")
			end
		end
		
		icon:addChild(touchSp,2)
		if priority == nil then
			priority = -(layerNum-1)*20-3
		end
		touchSp:setTouchPriority(priority)
		touchSp:setAnchorPoint(ccp(0.5,0.5))
		touchSp:setPosition(icon:getContentSize().width*0.5,icon:getContentSize().height*0.5)
    end
end

function G_isTWPlat()
    local platName=math.floor(tonumber(PlatformManage:shared():getPlatformType())/1000)
    if platName==9004 then
        return true
    else
        return false
    end
end

function G_isLongLanguage()
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" and G_getCurChoseLanguage()~="ko" then
		return true
	else
		return false
	end
end

--显示奖励预览
function G_showReward(reward,layerNum,dialogSize,hideDescLb,title,descStr,btnStr,sureFun)
  if G_checkClickEnable()==false then
      do
          return
      end
  else
      base.setWaitTime=G_getCurDeviceMillTime()
  end
  local titlestr=title or getlocal("super_weapon_challenge_reward_preview")
  require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"
  if dialogSize==nil then
	dialogSize=CCSizeMake(600,800)
  end
  local award = FormatItem(reward,nil,true)
  local sd=acNationalDayAwardDialog:new()
  sd:init(true,true,layerNum+1,titlestr,"TankInforPanel.png",dialogSize,CCRect(130, 50, 1, 1),award,nil,btnStr,sureFun,false,descStr)
end

--显示奖励预览
function G_showReward2(reward,layerNum,dialogSize,hideDescLb,title,descStr,btnStr,sureFun,title2,reward2,titleStr3,reward3,titleStr4,reward4,titleStr5,reward5,titleStr6,reward6,isHappyday)
  local titlestr=title or getlocal("super_weapon_challenge_reward_preview")
  require "luascript/script/game/scene/gamedialog/activityAndNote/acDresstreeAwardDialog"
  if dialogSize==nil then
	dialogSize=CCSizeMake(600,800)
  end
  local award = FormatItem(reward,nil,true)
  local award2,award3,award4,award5,award6=nil,nil,nil,nil,nil
  if reward2 then
  	award2 = FormatItem(reward2,nil,true)
  end
  if reward3 then
  	award3 = FormatItem(reward3,nil,true)
  end
  if reward4 then
  	award4 = FormatItem(reward4,nil,true)
  end
  if reward5 then
  	award5 = FormatItem(reward5,nil,true)
  end
  if reward6 then
  	award6 = FormatItem(reward6,nil,true)
  end
  local sd=acDresstreeAwardDialog:new()
  sd:init(true,true,layerNum+1,titlestr,"TankInforPanel.png",dialogSize,CCRect(130, 50, 1, 1),award,nil,btnStr,sureFun,false,descStr,title2,award2,titleStr3,award3,titleStr4,award4,titleStr5,award5,titleStr6,award6,isHappyday)
end

function G_showReward3(layerNum,reward,desc)
  require "luascript/script/game/scene/gamedialog/activityAndNote/showRewardDialog"
  local award = FormatItem(reward,nil,true)
  local sd=showRewardDialog:new()
  sd:init(layerNum,award,desc)
end

--显示奖励预览
function G_showReward_new(layerNum,dialogSize,btnStr,sureFun,titleTb,rdTb,titleStr,effTb,btnEnabled,isRewardTb, bgpic, bgRect, closePic,rBkg, rFontColor, botDesc,type)
  require "luascript/script/game/scene/gamedialog/activityAndNote/showRewardDialog2"
  local sd=showRewardDialog2:new()
  sd:init(layerNum+1,dialogSize,btnStr,sureFun,titleTb,rdTb,titleStr,effTb,btnEnabled,isRewardTb, bgpic, bgRect, closePic, rBkg, rFontColor, botDesc,type)
end

-- 奖励预览 一行显示一个道具，图标后面加名字和奖励数量
function G_showReward4(layerNum,dialogSize,btnStr,sureFun,rCfg,titleStr,btnEnabled, descStr, ptb)
	require "luascript/script/game/scene/gamedialog/activityAndNote/showRewardDialog3"
	local td = showRewardDialog3:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = dialogSize.width, height = dialogSize.height, noTouch=true, dataTb={btnStr=btnStr, btnCallFunc=sureFun, rCfg=rCfg, btnEnabled=btnEnabled, topDesc=descStr}}
	if ptb then
		for k, v in pairs(ptb) do
			params[k]=v
		end
	end
	td:init(params)
end

-- 奖励预览 一行显示n各个图标，只展示道具图标的情况，标题下面可以有描述
function G_showReward5(layerNum,dialogSize,descStr,rCfg,titleStr, eachLineNum,ptb)
	if not(ptb) then
		ptb = {}
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/showRewardDialog4"
	local td = showRewardDialog4:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = dialogSize.width, height = dialogSize.height, noTouch=true, dataTb={topDesc=descStr, bottomDesc=ptb.bottomDesc, bottomDescColor=ptb.bottomDescColor, rCfg=rCfg, eachLineNum=eachLineNum, noFormat=ptb.noFormat,showProNum = ptb.showProNum,okFunc = ptb.okFunc,okBtnStr = ptb.okBtnStr or ""}}
	if ptb.closeCallBack then
		params.closeCallBack = ptb.closeCallBack
	end
	td:init(params)
end

-- 奖励预览 一行两个道具，带名字和数量，标题下面可以有描述
function G_showReward6(layerNum,dialogSize,descStr,rCfg,titleStr, eachLineNum,ptb)
	if not(ptb) then
		ptb = {}
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/showRewardDialog5"
	local td = showRewardDialog5:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = dialogSize.width, height = dialogSize.height, noTouch=true, dataTb={topDesc=descStr, rCfg=rCfg, eachLineNum=eachLineNum, noFormat=ptb.noFormat,showProNum = ptb.showProNum,okFunc = ptb.okFunc,btnPicTb = ptb.btnPicTb,okBtnStr = ptb.okBtnStr or ""}}
	td:init(params)
end

-- 添加底部返回按钮，背景为黑色的条
function G_addBottomBackBtn(parent,callback,zOrder,touchPriority,posX,btnStr)
	
	local btnBg = CCSprite:createWithSpriteFrameName("ladder_bottom_bg.png")
	btnBg:setAnchorPoint(ccp(0.5,0))
	btnBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
	parent:addChild(btnBg,zOrder)

	if callback then
		local btnStr1 = getlocal("coverFleetBack")
		if btnStr then
			btnStr1 = btnStr
		end
	    local backItem=GetButtonItem6("newUI_btn4.png",callback,btnStr1,22)
	    backItem:setAnchorPoint(ccp(1,0.5))
	    local btnPosX = posX or (btnBg:getContentSize().width-20)
	    backItem:setPosition(ccp(btnPosX,btnBg:getContentSize().height/2))
	    local backBtn=CCMenu:createWithItem(backItem)
	    backBtn:setTouchPriority(touchPriority)
	    backBtn:setPosition(ccp(0,0))
	    btnBg:addChild(backBtn,1)
	end

    return btnBg
end

function FormatItem2(rewardTb,isAddBag,isShow,multiple,bgLayer,includeZore,noFormat,sortByIndex)
	local reward={}
	if rewardTb == nil then
		do return reward end
	end
	local multiple=multiple or 1
	if noFormat ~= true then
		if rewardTb[1] then
			for k,v in pairs(rewardTb) do
		        local item=FormatItem(v,includeZore,sortByIndex)
		        table.insert(reward,item[1])
		    end
		else
			reward=FormatItem(rewardTb,includeZore,sortByIndex)
		end
	else
		reward = rewardTb
	end
	for m,n in pairs(reward) do
		n.num=n.num*multiple
	end
	--print("----------FormatItem2------------")
	--G_dayin(reward)
	--print("----------FormatItem2------------")
	if isAddBag then
		for m,n in pairs(reward) do
    		G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
    	end        	
    end
    if isShow then
        if reward and reward[1] and reward[1].key and reward[1].key=="p1701" then
            reward[1].pic="propIcon_p6896.png"
        end
        G_showRewardTip(reward,true,nil,nil,nil,bgLayer)
    end
    return reward
end

function G_copyToClipboard(textStr)
    if G_isIOS()==false then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="copyToClipboard"
        tmpTb["parms"]["text"]=textStr
        local cjson=G_Json.encode(tmpTb)
        local str =G_accessCPlusFunction(cjson)
    else
        local tmpTb={}
        tmpTb["action"]="copyToClipboard"
        tmpTb["parms"]={}
        tmpTb["parms"]["text"]=textStr
        local cjson=G_Json.encode(tmpTb)
        local str =G_accessCPlusFunction(cjson)
    end
end
--判断是不是国内（包括港台）
function G_isZhCNorZhTW()
	local gcountry
	if platCfg.platCfgCountry[G_curPlatName()] ~= nil then
		gcountry=platCfg.platCfgCountry[G_curPlatName()]
	end
	if gcountry and (gcountry == "zh_CN" or gcountry == "zh_TW" )then
		return true
	end
	return false
end

--根据服务器ID获取服务器名称（跨服战专用，需要考虑合服的zoneid变化）
function GetServerNameByIDForServerWar(id)
    if serverCfg.allserver then
        for kk,vv in pairs(serverCfg.allserver) do
            for k,v in pairs(vv) do
                if tonumber(id)==tonumber(v.zoneid) and (v.oldzoneid==nil or tonumber(v.oldzoneid)==0) then
                    local zoneName=v.name
                    return GetServerName(zoneName)
                end
            end
        end
    end
    return "Mysterious Server"
end

--每人只统计一次，用st作区分
function G_dadianPlayerForOnce(dkey, st)
    local saveKey = string.format("zid%s.uid%s.%s", tostring(base.curZoneID), tostring(playerVoApi:getUid()), dkey)
    local str = CCUserDefault:sharedUserDefault():getStringForKey(saveKey)
    local flag = 0
    if str and str ~= "" then
        local tb = G_Json.decode(str)
        if tonumber(tb.st) == tonumber(st) then
            flag = tonumber(tb.flag)
        end
    end
    if flag == 0 then 
        G_dadian2(dkey, 1)

        local tb = {st = st, flag = 1}
        CCUserDefault:sharedUserDefault():setStringForKey(saveKey, G_Json.encode(tb))
        CCUserDefault:sharedUserDefault():flush()
    end
end

function G_dadian2(key,num)
	local events={}
    events[key]={type=2,value=num or 1}
    statisticsHelper:behaviorEvents(events)
end

--oneKey 只发送一次，实用统计参与用户数量之类
function G_dadian(events,oneKey,totalNum)
	local function sendFun()
		-- print("打点................")
		-- G_dayin(events)
		statisticsHelper:behaviorEvents(events)
	end
	if oneKey then
		local keyStr=oneKey..tostring(playerVoApi:getUid())
        local senData=CCUserDefault:sharedUserDefault():getIntegerForKey(keyStr)
        if senData and senData==1 then
        else
            CCUserDefault:sharedUserDefault():setIntegerForKey(keyStr,1)
            CCUserDefault:sharedUserDefault():flush()
            sendFun()
        end
    -- elseif totalNum then
    -- 	local keyStr=oneKey..tostring(playerVoApi:getUid())
    --     local senData=CCUserDefault:sharedUserDefault():getIntegerForKey(keyStr)
    --     if senData and senData<totalNum then
    --     	events.type=2
    --     	events.value=totalNum-senData
    --     	statisticsHelper:behaviorEvents(events)
    --     else
    --     	events.type=2
    --     	events.value=totalNum
    --     	statisticsHelper:behaviorEvents(events)
    --         CCUserDefault:sharedUserDefault():setIntegerForKey(keyStr,totalNum)
    --         CCUserDefault:sharedUserDefault():flush()
    --         statisticsHelper:behaviorEvents(events)
    --     end
	else
		sendFun()
	end
end

--3k是否绑定手机
function G_isBindPhone()
	-- if G_curPlatName()=="9002002" and G_Version>=31 then
	--   	local tmpTb={}
	--     tmpTb["action"]="3kIsBindPhone"
	--     tmpTb["parms"]={}
	--     local cjson=G_Json.encode(tmpTb)
	--     return G_accessCPlusFunction(cjson)=="1"
    -- elseif (G_curPlatName()=="9001001" and G_Version>=24) or (G_curPlatName()=="9003001" and G_Version>=20) then
    --     deviceHelper:luaPrint("G_getBindPhoneStatus...")
    --     local tmpTb={}
    --     tmpTb["action"]="customAction"
    --     tmpTb["parms"]={}
    --     tmpTb["parms"]["type"]="getBindPhoneStatus"
    --     local cjson=G_Json.encode(tmpTb)
    --     return G_accessCPlusFunction(cjson)=="true"
	-- end
	if G_curPlatName()=="9001001" and G_Version>=41 then
		deviceHelper:luaPrint("getBindPhoneStatus...")
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="getBindPhoneStatus"
        local cjson=G_Json.encode(tmpTb)
        return G_accessCPlusFunction(cjson)=="true"
	end
	return true
end

--3k绑定手机界面
function G_bindPhone()
	-- if G_curPlatName()=="9002002" and G_Version>=31 then
	--   	local tmpTb={}
	--     tmpTb["action"]="bindPhone"
	--     tmpTb["parms"]={}
	--     local cjson=G_Json.encode(tmpTb)
	--     G_accessCPlusFunction(cjson)
    -- elseif (G_curPlatName()=="9001001" and G_Version>=24) or (G_curPlatName()=="9003001" and G_Version>=20) then
    --     deviceHelper:luaPrint("G_showBindPhoneView...")
    --     local tmpTb={}
    --     tmpTb["action"]="customAction"
    --     tmpTb["parms"]={}
    --     tmpTb["parms"]["type"]="showBindPhoneView"
    --     local cjson=G_Json.encode(tmpTb)
    --     G_accessCPlusFunction(cjson)
	-- end
	if G_curPlatName()=="9001001" and G_Version>=41 then
		deviceHelper:luaPrint("openBindphonePage...")
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="openBindphonePage"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
	end
end

--游戏内添加绑定ID(GUID)方式  String getGUID()
function G_getGUID()
    local data=""
    if G_curPlatName()=="9002002" and G_Version>=31 then
        local tmpTb={}
        tmpTb["action"]="getGuid"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        data=G_accessCPlusFunction(cjson)
    elseif (G_curPlatName()=="9001001" and G_Version>=24) or (G_curPlatName()=="9003001" and G_Version>=20) or G_curPlatName()=="9001007" then
        deviceHelper:luaPrint("getGUID...")
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="getGUID"
        local cjson=G_Json.encode(tmpTb)
        data=G_accessCPlusFunction(cjson)
    end

    -- if data and data~="" then
    -- 	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("getGuid_success"),30)
    -- end
end

--返回loading图动态1还是静态0
function G_getLoadingVersion()
	if platCfg.newLoadingCfg[G_curPlatName()] ~= nil and G_Version and G_Version>=tonumber(platCfg.newLoadingCfg[G_curPlatName()]) then
        --[[
        if G_curPlatName() =="9001001" then
	    	local key="loadingVersion"
		    local valueStr= CCUserDefault:sharedUserDefault():getStringForKey(key)
		    if valueStr ~= "" and tonumber(valueStr) ~= nil then--存储过
		    	return tonumber(valueStr)
		    else
			    local serverData=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_lastLoginSvr))
			    if serverData == "" then--没有登录过
				    local newValue = math.floor(G_getCurDeviceMillTime()%2)
				    CCUserDefault:sharedUserDefault():setStringForKey(key,tostring(newValue))
				    CCUserDefault:sharedUserDefault():flush()
				    return newValue
			    end
			end
		end
        -]]
		return 1
	end
	return 0
end

function G_addRateBtn(layer,type,layerNum,xPos,yPos,params)
	if(base.shenheRate==1)then
	else
		return 
	end

	local yOffset1 = 0
	local yOffset2 = 0
	if G_isIphone5() == true or G_isIphoneX() == true then
		yOffset1 = 20
		yOffset2 = 50
	end

	local posX,posY,num
	if(type=="hjby")then --海军兵营
		posX,posY = G_VisibleSizeWidth/2+130,G_VisibleSizeHeight-300
		num = 10
	elseif(type=="xytb1")then --幸运探宝普通
		posX,posY = G_VisibleSizeWidth/2+220,G_VisibleSizeHeight-183
		num = 45
	elseif(type=="xytb2")then --幸运探宝高级
		posX,posY = G_VisibleSizeWidth/2+160,G_VisibleSizeHeight-183
		num = 45
	elseif(type=="xrzm")then --将领新锐招募
		posX,posY = G_VisibleSizeWidth/2+80,G_VisibleSizeHeight-120
		num = 14
	elseif(type=="cjzb")then --超级装备
		posX,posY = 110,G_VisibleSizeHeight-315-yOffset2
		num = 8
	elseif(type=="jlzb")then --将领装备
		posX,posY = G_VisibleSizeWidth/2,G_VisibleSizeHeight-105
		num = 6
	elseif(type=="plane")then --飞机技能
		posX,posY = 110,G_VisibleSizeHeight-315-yOffset2
		num = 8
	elseif(type=="tactical")then --战术组件
		posX,posY = 110,G_VisibleSizeHeight-315-yOffset2
		num = 11
	elseif(type=="cjzbred")then -- 红色装备抽奖
		posX,posY = 110,G_VisibleSizeHeight-190
		num = 8
	elseif(type=="planeOL")then--战机过载
		posX,posY = 110,G_VisibleSizeHeight-315-yOffset2
		num = 9
	elseif type=="heroAdj" then
		num = 5
	elseif type=="armyUniform" then
		num = 4
	end

	if xPos then
		posX = xPos
	end
	if yPos then
		posY = yPos
	end

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")
	local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/rateDialog"        
        local td = rateDialog:new()
        td:init(layerNum+1,type,num)
    end
    local btnPic = "newUI_btn9.png"
    local btnPicDown = "newUI_btn9.png"
    local descStr = getlocal("sh_rate_desc")
    local btnScale = 0.8
    local descFontSize = 25
    if params then
    	if params.btnPic then
	    	btnPic = params.btnPic
	    	if params.btnPicDown then 
	    		btnPicDown = params.btnPicDown
	    	else
	    		btnPicDown = btnPic
	    	end
	    end
    	if params.btnScale then 
    		btnScale = params.btnScale
    	end
    	if params.descFontSize then 
    		descFontSize = params.descFontSize
    	end
    	if params.descStr then
    		descStr=params.descStr
    	end
    end
    local menuItemDesc=GetButtonItem(btnPic,btnPicDown,btnPicDown,touch,nil,nil,0)
	if type=="heroAdj" or type=="armyUniform" or type=="hjby" then
		menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
		menuItemDesc:setPosition(posX,posY)
	else
		menuItemDesc:setAnchorPoint(ccp(0,0.5))
	    menuItemDesc:setPosition(ccp(posX+20,posY))
	end
    menuItemDesc:setScale(btnScale)

    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(layerNum-1)*20-5)
    menuDesc:setPosition(0,0)
    layer:addChild(menuDesc,20)

    local descLb = GetTTFLabel(descStr,descFontSize)
    if type=="heroAdj" or type=="armyUniform" or type=="hjby" then
    	descLb:setAnchorPoint(ccp(0.5,1))
	    descLb:setPosition(menuItemDesc:getContentSize().width/2,0)
    else
	    descLb:setAnchorPoint(ccp(1,0.5))
	    descLb:setPosition(-5,menuItemDesc:getContentSize().width/2)
	end
	if params then
		if params.lbPos then
			descLb:setAnchorPoint(ccp(0.5,1))
	    	descLb:setPosition(params.lbPos)
		end
	end
    menuItemDesc:addChild(descLb,2)

    return menuItemDesc
end

--跳转官网
function G_gotoOfficialWebsite()
	local tmpTb={}
    tmpTb["action"]="openUrl"
    tmpTb["parms"]={}
    tmpTb["parms"]["url"]=G_getIsMustHttps("http://cjjd.kkk5.com/gonggao/201711_23069.html")
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end 
function G_showLandType(layerNum,landPosX,landPosY)
	local landTypeLayer
	local function onClose()
		if(landTypeLayer)then
			landTypeLayer:removeFromParentAndCleanup(true)
			landTypeLayer=nil
		end
	end
	landTypeLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onClose)
	landTypeLayer:setTouchPriority(-(layerNum-1)*20-1)
	landTypeLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	landTypeLayer:setOpacity(120)
	landTypeLayer:setAnchorPoint(ccp(0,0))
	landTypeLayer:setPosition(ccp(0,0))
	sceneGame:addChild(landTypeLayer,layerNum)
	local bgHeight,tmpLb
	tmpLb=GetTTFLabelWrap(getlocal("world_ground_buff_title"),25,CCSizeMake(410,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	if(tmpLb:getContentSize().height>40)then
		bgHeight=400
	else
		bgHeight=375
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),onClose)
	dialogBg:setContentSize(CCSizeMake(450,bgHeight))
	dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	landTypeLayer:addChild(dialogBg)
	local function getPositionByIndex(index)
		local groundX,groundY
		if(index==1)then
			groundX=landPosX-1
			groundY=landPosY-1
		elseif(index==2)then
			groundX=landPosX
			groundY=landPosY-1
		elseif(index==3)then
			groundX=landPosX+1
			groundY=landPosY-1
		elseif(index==4)then
			groundX=landPosX-1
			groundY=landPosY
		elseif(index==5)then
			groundX=landPosX
			groundY=landPosY
		elseif(index==6)then
			groundX=landPosX+1
			groundY=landPosY
		elseif(index==7)then
			groundX=landPosX-1
			groundY=landPosY+1
		elseif(index==8)then
			groundX=landPosX
			groundY=landPosY+1
		elseif(index==9)then
			groundX=landPosX+1
			groundY=landPosY+1
		end
		return groundX,groundY
	end
	local groundList={}
	for i=1,9 do
		local groundX,groundY=getPositionByIndex(i)
		local gType=worldBaseVoApi:getGroundType(groundX,groundY)
		local function showGroundDetail()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			if(gType)then
				local tabStr={}
				local tabColor={}
				local td=smallDialog:new()
				local attackCfg=worldGroundCfg[gType]
				for k,v in pairs(attackCfg.attType) do
					local valueStr
					if(attackCfg.attValue[k]>0)then
						valueStr="+"..attackCfg.attValue[k]
						table.insert(tabColor,1,G_ColorGreen)
					else
						valueStr=attackCfg.attValue[k]
						table.insert(tabColor,1,G_ColorRed)
					end
					table.insert(tabColor,1,G_ColorWhite)
					table.insert(tabStr,1,getlocal("world_ground_effect_"..v).." "..valueStr.."%")
					table.insert(tabStr,1,"\n")
				end
				local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,25,tabColor,getlocal("world_ground_name_"..gType).." ("..groundX..","..groundY..")")
				sceneGame:addChild(dialog,layerNum+1)
			else
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_ground_no_ground"),30)
			end
		end
		local groundBg
		if(i==5)then
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg.png",CCRect(20,20,10,10),showGroundDetail)
		else
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(20,20,10,10),showGroundDetail)
		end
		groundBg:setTouchPriority(-(layerNum-1)*20-2)
		groundBg:setContentSize(CCSizeMake(120,65))
		local tmpX=(i - 1)%3*125 + 95
		local tmpY=bgHeight - 70 - math.floor((i - 1)/3)*70
		groundBg:setPosition(ccp(tmpX,tmpY))

		local groundIcon
		if(gType==nil)then
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_0.png")
		else
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_"..tonumber(gType)..".png")
		end
		groundIcon:setPosition(ccp(groundBg:getContentSize().width/2,groundBg:getContentSize().height/2-5))
		groundBg:addChild(groundIcon)
		dialogBg:addChild(groundBg)
		groundList[i]=groundBg
	end
	local direction=worldBaseVoApi:getAttackDirection(landPosX,landPosY,playerVoApi:getMapX(),playerVoApi:getMapY())
	if(direction==nil)then
		do return end
	end
	local arrowSP=G_getDirectionSp(direction)
	local bgPosX,bgPosY=groundList[direction]:getPosition()
	local bgSize=groundList[direction]:getContentSize()
	local posX,posY
	if(direction==1)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY - bgSize.height/2
	elseif(direction==2)then
		posX=bgPosX
		posY=bgPosY - bgSize.height/2
	elseif(direction==3)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY - bgSize.height/2
	elseif(direction==4)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY
	elseif(direction==5)then
		posX=bgPosX
		posY=bgPosY
	elseif(direction==6)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY
	elseif(direction==7)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY + bgSize.height/2
	elseif(direction==8)then
		posX=bgPosX
		posY=bgPosY + bgSize.height/2
	elseif(direction==9)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY + bgSize.height/2
	end
	arrowSP:setPosition(ccp(posX,posY))
	dialogBg:addChild(arrowSP)
	local buffDescLb=GetTTFLabelWrap(getlocal("world_ground_buff_title"),25,CCSizeMake(410,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	buffDescLb:setAnchorPoint(ccp(0,1))
	buffDescLb:setPosition(ccp(20,bgHeight - 250))
	dialogBg:addChild(buffDescLb)
	local posY=bgHeight - 250 - buffDescLb:getContentSize().height
	local attackCfg=worldBaseVoApi:getAttackGroundCfg(landPosX,landPosY)
	for k,v in pairs(attackCfg.attType) do
		local buffLb=GetTTFLabel(getlocal("world_ground_effect_"..v),23)
		buffLb:setAnchorPoint(ccp(0,1))
		buffLb:setPosition(ccp(20,posY))
		dialogBg:addChild(buffLb)

		local buffValue=attackCfg.attValue[k].."%"
		if(attackCfg.attValue[k]>=0)then
			buffValue="+"..buffValue
		end
		local buffValueLb=GetTTFLabel(buffValue,25)
		if(attackCfg.attValue[k]>0)then
			buffValueLb:setColor(G_ColorGreen)
		elseif(attackCfg.attValue[k]<0)then
			buffValueLb:setColor(G_ColorRed)
		end
		buffValueLb:setAnchorPoint(ccp(0,1))
		buffValueLb:setPosition(ccp(35 + buffLb:getContentSize().width,posY))
		dialogBg:addChild(buffValueLb)
		posY=posY-30
	end
end


function G_showFleetSlotInfoDialog(layerNum,slotVo,parent)
	-- 海域战争的详细
	if slotVo.type==9 and slotVo.seaWarFlag~=nil and slotVo.seaWarFlag>0 then
		require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDDomainWarSlotInfoDialog"
		local td=aDDomainWarSlotInfoDialog:new(slotVo)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fleetInfoTitle1"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    elseif slotVo.allianceGather and slotVo.aGatherUid then -- 军团集结队伍 只能查看自己的部队
    	fireLandVoApi:showGatherPartnerTroop(layerNum,parent,playerVoApi:getUid())
	else
		require "luascript/script/game/scene/gamedialog/warDialog/tankAttackInfoDialog"
		local td = tankAttackInfoDialog:new(slotVo)
		local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fleetInfoTitle1"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
end

-- 前端使用保护罩之后，刷新数据
function G_addSelfProtectHandler(sData)
	if sData and sData.data and sData.data.props and sData.data.props.info and sData.data.props.info[1] and sData.data.props.info[1].et then
		playerVo.protect = sData.data.props.info[1].et
	end
	if worldScene then
		worldScene:addProtect()
	end
end

-- 前端解除保护罩之后，刷新数据
function G_removeSelfProtectHandler()
	playerVo.protect = 0
	if worldScene then
		worldScene:removeProtect()
	end
end

--得到GM玩家用来显示的名字（只是名字显示，不参与真实数据）
function G_getShowNameForGm(uid,name)
	if uid and name then
		uid = tonumber(uid)
		if uid and uid >= 10000 then
		    if GM_UidCfg and GM_UidCfg[uid] == 1 then
				if string.len(name) > 3 and string.sub(name,1,3) ~= getlocal("gm_nameAdd") then
				    return getlocal("gm_nameAdd")..name
				end
			end
		end
	end
	return name
end

--创建一个红点提示
function G_createTipSp(target,pos,scale,visible)
	if target==nil then
		do return nil end
	end
	local scale=scale or 0.6
	local pos=pos or ccp(target:getContentSize().width-15,target:getContentSize().height-15)
	local visible=visible or false
    local freeTipSp=CCSprite:createWithSpriteFrameName("newNumBg.png")
    freeTipSp:setScale(scale)
    freeTipSp:setPosition(pos)
    freeTipSp:setVisible(visible)
    target:addChild(freeTipSp,1)

    return freeTipSp
end

function G_getNewDialogBg(size,titleStr,titleSize,callback,layerNum,isShowClose,closeCallBack,titleColor)
	local function touchHandler()
		if callback then
			callback()
		end
	end
    local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,2,1),touchHandler)
    dialogBg:setContentSize(size)
    local titleBg=CCSprite:createWithSpriteFrameName("new_content_black.png")
    titleBg:setAnchorPoint(ccp(0.5,0.5))
    titleBg:setPosition(size.width/2,size.height-23)
    titleBg:setOpacity(0)
    dialogBg:addChild(titleBg)
    local titleLb
    if titleStr and titleSize then
	    titleLb=GetTTFLabelWrap(titleStr,22,CCSizeMake(size.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    titleLb:setPosition(getCenterPoint(titleBg))
	    titleBg:addChild(titleLb)
	end

    local closeBtn,closeBtnItem
    if isShowClose and isShowClose==true then
	    local function close()
	        PlayEffect(audioCfg.mouseClick)
	        if closeCallBack then
	        	closeCallBack()
	        end
	    end
	    closeBtnItem=GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
	    closeBtnItem:setPosition(ccp(0,0))
	    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
	     
	    closeBtn=CCMenu:createWithItem(closeBtnItem)
	    closeBtn:setTouchPriority(-(layerNum-1)*20-8)
	    closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width-12,size.height-closeBtnItem:getContentSize().height-10))
	    dialogBg:addChild(closeBtn,2)
    end

    return dialogBg,titleBg,titleLb,closeBtnItem,closeBtn
end


function G_touchedItem(touchSp,callback,targetScale)
	if touchSp then
		local targetScale=targetScale or 0.9
		local scale=touchSp:getScale()
		local scaleTo1=CCScaleTo:create(0.1,targetScale)
		local scaleTo2=CCScaleTo:create(0.1,scale)
		local acArr=CCArray:create()
		acArr:addObject(scaleTo1)
		acArr:addObject(scaleTo2)
		local function actionEnd()
			if callback then
				callback()
			end
		end
		local callFunc=CCCallFunc:create(actionEnd)
		acArr:addObject(callFunc)
		local seq=CCSequence:create(acArr)
		touchSp:runAction(seq)
	end
end

--flag：1或-1，1是先往左，-1是先往右
--space：晃动距离
function G_actionArrow(flag,space)
	if space==nil then
		space=20
	end
    local scale1=1
    local scale2=2
    if flag==1 then
        scale1=1
        scale2=2
    end
    local acArr1=CCArray:create()
    local mvBy1=CCMoveBy:create(1,ccp(-space*flag,0))
    acArr1:addObject(mvBy1)
    local spawn1=CCSpawn:create(acArr1)
    local acArr2=CCArray:create()
    local mvBy2=CCMoveBy:create(1,ccp(space*flag,0))
    acArr2:addObject(mvBy2)
    local spawn2=CCSpawn:create(acArr2)
    local acArr=CCArray:create()
    acArr:addObject(spawn1)
    acArr:addObject(spawn2)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    return repeatForever
end

--设置多语言文字大小 bigSize国内字号 smallSize长文字的字号 langType只有这个语言的时候修改
function G_getLS(bigSize,smallSize,langType)
	--如果有过滤语言
	if langType then
		if G_getCurChoseLanguage()==langType then
			return smallSize
		else
			return bigSize
		end
	end
	--如果没有过滤语言，默认所有长的语言
	if G_isLongLanguage()==true then
		return smallSize
	else
		return bigSize
	end
end

-- 显示奖励及操作按钮的通用面板
-- rewardTb：经过FormatItem的奖励table
-- btnTb：按钮的信息 { {handler=触摸方法,click=是否可点击,name=按钮名称} }
function G_showRewardSmallDialog(layerNum,rewardTb,btnTb,titleStr,descStr)
    require "luascript/script/game/scene/gamedialog/serverCompetition/serverCompetitionRewardSmallDialog"
    local td=serverCompetitionRewardSmallDialog:new()
    td:init(layerNum,rewardTb,btnTb,titleStr,descStr)
end

-- 显示奖励及操作按钮的通用面板2
-- rewardTb：经过FormatItem的奖励table
-- btnTb：按钮的信息 { {handler=触摸方法,click=是否可点击,name=按钮名称} 
-- 竖向tableview
function G_showRewardSmallDialog2(layerNum,rewardTb,btnTb,titleStr,bottomDescStr,topDescStr,height,params)
    require "luascript/script/componet/commonRewardDisplaySD"
    local td=commonRewardDisplaySD:new(height)
    td:init(layerNum,rewardTb,btnTb,titleStr,bottomDescStr,topDescStr,params)
end

-- 购买物品时选择物品数量的弹板
function G_showChooseBuyNumDialog(ptb,callback)
    require "luascript/script/componet/commonChooseBuyNum"
    local td=commonChooseBuyNum:new()
    td:init(ptb.layerNum,ptb.buyItem,ptb.costItem,ptb.costTb,ptb.maxNum,ptb.useNum,ptb.btnStr,callback)
end


--设置多语言文字大小 bigSize国内字号 smallSize长文字的字号 langType只有这个语言的时候修改
function G_getLS(bigSize,smallSize,langType)
	--如果有过滤语言
	if langType then
		if G_getCurChoseLanguage()==langType then
			return smallSize
		else
			return bigSize
		end
	end
	--如果没有过滤语言，默认所有长的语言
	if G_isLongLanguage()==true then
		return smallSize
	else
		return bigSize
	end
end

function G_getLS2(bigSize,smallSize,langType)
	if(bigSize<=100)then
		return G_getLS(bigSize,smallSize,langType)
	end

	--如果有过滤语言
	if langType then
		if G_getCurChoseLanguage()==langType then
			return tostring(bigSize).."_"..tostring(smallSize)
		else
			return bigSize
		end
	end
	--如果没有过滤语言，默认所有长的语言
	if G_isLongLanguage()==true then
		return tostring(bigSize).."_"..tostring(smallSize)
	else
		return bigSize
	end
end

function G_getMsgByLanguage(msg)
	if msg and type(msg) == "string" and msg ~= "" then
		local language=G_getCurChoseLanguage()
		-- print("~~~~~~~~~msg: ", msg,language)
		local startIndex,endIndex = string.find(msg,"%["..language.."%]")
		-- print("~~~~~~~~~~startIndex: ", startIndex, endIndex)
		if endIndex == nil then
		    startIndex,endIndex = string.find(msg,"%[all%]")
		    -- print("~~~~~~~~~~startIndex 2: ", startIndex, endIndex)
		end
		if endIndex ~= nil and endIndex < string.len(msg) then
			local startIndex2,endIndex2 = string.find(msg,"%[",endIndex+1)
			-- print("~~~~~~~~~~startIndex 3: ", startIndex2, endIndex2)
			if startIndex2 ~= nil and startIndex2 > 1 then
			    msg = string.sub(msg,endIndex+1,startIndex2-1)
			else
			    msg = string.sub(msg,endIndex+1,-1)
			end
		end
    end
    return msg
end

--特殊要求不要加参数，通过返回的对象自己改
function G_getBtn(pic1,pic2,callFun,labStr,lbSize,layerNum,bkg,deepIdx)
	local function onClick(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        if callFun then
        	callFun(tag,object)
        end
    end

    local btn=GetButtonItem(pic1,pic2,pic2,onClick,11,labStr,G_getLS(lbSize,lbSize-5))
    local menu = CCMenu:createWithItem(btn)
    local lab=tolua.cast(btn:getChildByTag(11),"CCLabelTTF")
    menu:setTouchPriority(-(layerNum-1)*20-(deepIdx or 2))
    bkg:addChild(menu)
    return btn,menu,lab
end

function G_cache_getInt(str)
	return CCUserDefault:sharedUserDefault():getIntegerForKey(str..playerVoApi:getUid()) or -1
end

function G_cache_setInt(str,num)
	CCUserDefault:sharedUserDefault():setIntegerForKey(str..playerVoApi:getUid(),num)
    CCUserDefault:sharedUserDefault():flush()
end

-- 每日提示面板，可以勾选当日不再提示按钮
-- params 参数table
-- title:标题（不传则标题默认为“提示”）
-- content:提示内容文字（不传默认为空）
-- name:本地存储默认key(不传不行)
function G_showDailyPromptSmallDialog(layerNum,params,closeCallBack)
	require "luascript/script/componet/dailyPromptSDNew"
	local td = dailyPromptSDNew:new()
	local titleStr = getlocal("dialog_title_prompt")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 360, dataTb={params=params, closeCallBack=closeCallBack}}
	td:init(params)

	do return end

	-- 旧版
    require "luascript/script/componet/dailyPromptSmallDialog"
    local td=dailyPromptSmallDialog:new()
    td:init(layerNum,params,closeCallBack)
end

function G_checkNeedPrompt(name)
	local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@dailyPrompt".."@"..name
    local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr==nil or valueStr=="" then
    	return true 
    else
    	valueStr = tonumber(valueStr) or 0
    	if G_isToday(valueStr)==true then
	    	return false
	    else
	    	return true
	    end
    end
end

function G_getSxByNum(totalNum,curIdx,sw,panelW)
	local tw=totalNum*(sw+10)
	local sx=panelW*0.5-tw*0.5
	local curX=sx+(curIdx)*sw

	return curX
end
-- 获取战报内容显示顺序
function G_getContentCellIdx(start,key)
	local indexTb = {}
	local num = start
	if base.tenderSwitch==1 then
		indexTb["tender"] = num
		num = num + 1
	end
	if base.plane==1 then
		indexTb["plane"] = num
		num = num + 1
	end
	if base.heroSwitch==1 then
		indexTb["hero"] = num
		num = num + 1
	end
	if base.ifAccessoryOpen==1 then
		indexTb["ac"] = num
		num = num + 1
	end
	if base.armor==1 then
		indexTb["armor"] = num
		num = num + 1
	end
	if base.superEquipSwitch==1 then
		indexTb["se"] = num
		num = num + 1
	end
	if base.alienWeaponSwitch==1 then
		indexTb["aw"] = num
		num = num + 1
	end
	return indexTb[key] or 999
end





function G_getEncodeStr(urlParamTb)
	local flag = false
	if G_isKakao() == true then
	    flag = true
	end
	if urlParamTb and type(urlParamTb)=="table" then
	    local parmTb = {}
	    for k,v in pairs(urlParamTb) do
	   	    if v then
	            if flag == true and type(v) ~= "number" then
	               table.insert(parmTb,tostring(k) .. "=" .. HttpRequestHelper:URLEncode(v))
	            else
			       table.insert(parmTb,tostring(k) .. "=" .. tostring(v)) 
			    end
			end
	    end
	    local urlParm = table.concat(parmTb,"&")
		if flag == true and urlParm then
			-- print("加密前",urlParm)
			-- urlParm = urlParm..'test={"a":"asd&iuo=","b":10}'
			-- urlParm = urlParm.."test%3d%7b%22a%22%3a%22asd%26iuo%3d%22%2c%22b%22%3a10%7d"
		    urlParm=deviceHelper:base64Encode(urlParm)
		    -- print("截取之前",urlParm)
		    -- print("时间戳",os.time())
		    
		    local qStr=string.sub(urlParm,1,2)
		    
		    local hStr=string.sub(urlParm,3)

		    local timeStr=deviceHelper:base64Encode(os.time())
		    
		    urlParm="pmtext="..qStr..string.sub(timeStr,1,5)..hStr

		    -- print("组合之后",urlParm)
		end
	    return urlParm
	end
    return urlParamTb
end


function G_createBotton(parent,pos,btnStrInfo,normalPic,selectPic,disablePic,callback,scale,priority,zorder,btnTag)
	local function touchHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if callback then
        	callback(tag,object)
        end
    end
    local btnItem
    if btnStrInfo then
    	local btnStr=btnStrInfo[1] or ""
    	local strSize=btnStrInfo[2] or 25
    	local color=btnStrInfo[3] or G_ColorWhite
    	btnItem=GetButtonItem(normalPic,selectPic,disablePic,touchHandler,btnTag,btnStr,strSize/scale,101)
    	local strLb=tolua.cast(btnItem:getChildByTag(101),"CCLabelTTF")
    	if strLb then
    		strLb:setColor(color)
    	end
    else
    	btnItem=GetButtonItem(normalPic,selectPic,disablePic,touchHandler,btnTag)
    end
    btnItem:setScale((scale or 1))
    local btnMenu=CCMenu:createWithItem(btnItem)
    btnMenu:setTouchPriority(priority or -1)
    btnMenu:setPosition(pos)
    parent:addChild(btnMenu,(zorder or 0))

    return btnItem,btnMenu
end

function G_playBoomAction(target,pos,callback,dt,scale)
	if target==nil then
		do return end
	end
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	spriteController:addPlist("public/ltzdz/ltzdzSegUpImgs.plist")
	spriteController:addTexture("public/ltzdz/ltzdzSegUpImgs.png")
 	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

 	local targetScale=scale or 3.5
    local frameSp=CCSprite:createWithSpriteFrameName("tisheng1.png")
    local frameArr=CCArray:create()
    for k=1,10 do
        local nameStr="tisheng"..k..".png"
        local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
	        frameArr:addObject(frame)
	    end
    end
    local animation=CCAnimation:createWithSpriteFrames(frameArr)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    frameSp:setAnchorPoint(ccp(0.5,0.5))
    frameSp:setPosition(pos)
    frameSp:setScale(targetScale)
    target:addChild(frameSp)

    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_ONE
    blendFunc.dst=GL_ONE_MINUS_SRC_COLOR
    frameSp:setBlendFunc(blendFunc)
    local function showSp()
        frameSp:setOpacity(255)
    end
    local function removeSp()
        frameSp:removeFromParentAndCleanup(true)
     	spriteController:removePlist("public/ltzdz/ltzdzSegUpImgs.plist")
	 	spriteController:removeTexture("public/ltzdz/ltzdzSegUpImgs.png")
    end
    local showCallFunc=CCCallFuncN:create(showSp)
    local removeCallFunc=CCCallFuncN:create(removeSp)
    local acArr=CCArray:create()
    acArr:addObject(showCallFunc)
    acArr:addObject(animate)
    acArr:addObject(removeCallFunc)
    local seq=CCSequence:create(acArr)
    frameSp:runAction(seq)

    local acArr2=CCArray:create()
	if dt and dt>0 then
    	local delayAction=CCDelayTime:create(dt)
    	acArr2:addObject(delayAction)
    end
    local function playEnd()
    	if callback then
    		callback()
    	end
    end
    local endCallBack=CCCallFuncN:create(playEnd)
	acArr2:addObject(endCallBack)
    local seq2=CCSequence:create(acArr2)
    target:runAction(seq2)
end

function G_is5x(num1,num2)
	if G_isIphone5()==true or G_isIphoneX()==true then
        return num1
    end
    return num2
end

function G_playParticle(target,pos,plist,positionType,autoRemoveFlag,scale,anchor,zorder,angle)
	if target==nil then
		do return end
	end
	local particleSp=CCParticleSystemQuad:create(plist)
	particleSp:setPositionType(positionType or kCCPositionTypeFree)
	particleSp:setAnchorPoint(anchor or ccp(0.5,0.5))
	particleSp:setPosition(pos)
	particleSp:setAutoRemoveOnFinish(autoRemoveFlag or false)
	particleSp:setScale(scale or 1)
    particleSp:setRotation(angle or 0)
	target:addChild(particleSp,(zorder or 0))

	return particleSp
end

-- 根据属性id取得通用buff名字
function G_getBuffNameById(buffIdx)
	if buffIdx then
	    local buffCfg = buffEffectCfg[buffIdx]
	    return getlocal(buffCfg.name) or ""
	end
end

-- 根据属性key获取属性id
function G_getFleetBuffIndexByKey(key)
	return G_buffKeyMap[key] or 0
end

-- 根据属性key获取属性配置
function G_getBuffEffectCfgByKey(key)
	return buffEffectCfg[G_getFleetBuffIndexByKey(key)]
end

--给一个精灵添加晃动动画
function G_addShake(target,shakeRange,shakeRate,repeatNum,dt)
	if target==nil then
		do return end
	end
    local time=shakeRate or 0.1
    local range=shakeRange or 20
    local delayTime=dt or 2
    local rotate1=CCRotateTo:create(time,range)
    local rotate2=CCRotateTo:create(2*time,-range)
    local rotate3=CCRotateTo:create(2*time,range/2)
    local rotate4=CCRotateTo:create(2*time,-range/2)
    local rotate5=CCRotateTo:create(time,0)
    local delay=CCDelayTime:create(delayTime)
    local acArr=CCArray:create()
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    acArr:addObject(rotate3)
    acArr:addObject(rotate4)
    acArr:addObject(rotate5)
    acArr:addObject(delay)
    local seq=CCSequence:create(acArr)
    if repeatNum and repeatNum>0 then
    	target:runAction(CCRepeat:create(seq,num))
    else
    	target:runAction(CCRepeatForever:create(seq))

    end
end

function G_isPopBoard(keyName)
	local dataKey= keyName .. "@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
	if localData and localData~="" then
		local arrTb=Split(localData,"_")

		if G_isToday(tonumber(arrTb[1])) then
			if tonumber(arrTb[2])==1 then
				return false
			else
				return true
			end
		else
			return true
		end
	end
	return true
	
end

-- sValue time_0 time_1
function G_changePopFlag(keyName,sValue)
	local dataKey= keyName .. "@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
	local localData=CCUserDefault:sharedUserDefault():setStringForKey(dataKey,sValue)
	CCUserDefault:sharedUserDefault():flush()
end

function G_showSecondConfirm(layerNum,istouch,isuseami,titleStr,contentDes,isCheck,callback1,callback2,cancelCallback,desInfo,addStrTb,btn1,btn2,closeFlag,nocancel)
	require "luascript/script/game/scene/gamedialog/secondConfirmShowSmallDialog"
    return secondConfirmShowSmallDialog:showListProp(layerNum,istouch,isuseami,titleStr,contentDes,isCheck,callback1,callback2,cancelCallback,desInfo,addStrTb,btn1,btn2,closeFlag,nocancel)
end

-- 新的二次确认弹板
function G_showSecondConfirmNew(layerNum,titleStr,contentDes,isCheck,callback1,callback2,cancelCallback)
	require "luascript/script/game/scene/gamedialog/secondConfirmNewSD"
	local td = secondConfirmNewSD:new()
	local dialogH = 310
	if isCheck == true then
		dialogH = 390
	end
	local dataTb = {
		contentDes = contentDes, -- 提示内容
		isCheck = isCheck, -- 带不带勾选框
		callback1 = callback1, -- 确认回调
		callback2 = callback2, -- 勾选回调
		cancelCallback = cancelCallback, -- 取消
		nocancel = nocancel, -- 没有取消按钮
	}
	local initData = {layerNum = layerNum, titleStr = titleStr, width = 540, height = dialogH, dataTb=dataTb, noTouch=true}
    td:init(initData)
end

function G_addHistoryBtn(type,bkg,layerNum,sx,sy,btnPic,btnNameStr,isShow,ptb)
	if base.harmonyversion~=1 and isShow == nil then
		return
	end
	local function historyHandler()
        local nameStrTb={
	        				{"commonRecruit","eliteRecruit","continuousRecruit"},
	        				{"history_lb1","history_lb2"},
	        				{"lotteryCommon","lotterySenior"},
	        				{"commonRecruit","history_lb3"},
	        				{"history_lb4","history_lb5"},
	        				{"history_lb6","history_lb7"},
	        				{"alienArms_lottery_low","alienArms_lottery_high"},
	        				{"tactical_lotteryCommon","tactical_lotterySenior2"},
	        				{"redEquip_lottery2","redEquip_lottery1"},
	        				{"history_lb4","history_lb5"},
	        				{"adjutant_get_btn2"},
	        				{"killRace_troop_buy_record"},
							{"ac_fglp_roulette_one"},
    					}
    	local nameStrT_sh={
	        				{"commonRecruit","eliteRecruit","continuousRecruit"},
	        				{"history_lb1","history_lb2"},
	        				{"harmony_lotteryCommon","harmony_lotterySenior"},
	        				{"commonRecruit","history_lb3"},
	        				{"history_lb4","history_lb5"},
	        				{"history_lb6","history_lb7"},
	        				{"alienArms_lottery_low","alienArms_lottery_high"},
	        				{"tactical_lotteryCommon","tactical_lotterySenior2"},
	        				{"redEquip_lottery2","redEquip_lottery1"},
	        				{"history_lb4","history_lb5"},
	        				{"adjutant_get_btn2"},
	        				{"killRace_troop_buy_record"},
							{"ac_fglp_roulette_one"},
    					}
    					
        -- 添加抽奖记录
	    local function callback(fn,data)
	        local ret,sData = base:checkServerData(data)
			if ret==true then
		        local log = sData.data.report
		        if log==nil or log[1]==nil then
		            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jzzz_lb19"),30)
		            do return end
		        end

		        local function getNameStr(idx)
		        	local mStr
		        	if base.harmonyversion == 1 then
		        		mStr=nameStrT_sh
		        	else
		        		mStr=nameStrTb
		        	end
		        	if idx==0 then
		        		idx=1
		        	end
		        	return getlocal(mStr[type][idx])
		        end

		        local record={}
	            if sData.data.report then
	                for k,v in pairs(sData.data.report) do
	                	local desc
	                	local nStr=getNameStr(v[2])
	                	desc=getlocal("history_title",{v[5],nStr})
						if type == 13 then
							desc=getlocal("ac_fglp_roulette_show_one",{v[5]})
						end 
							
		                reward={}
		                if type==8 then
		                	local award = {}
							for k1,v1 in pairs(v[3]) do
								if v1 and v1[1] and v1[2] then
									local newTb = {}
									newTb[v1[1]]=v1[2]
									table.insert(award,newTb)
				                end
			                end
							reward=FormatItem({tac=award})
		                else
			                if v[4] then
			                    table.insert(reward,FormatItem(v[4][1])[1])
			                end
							if type==3 then
								local xxxx=FormatItem(v[3])[1]
								table.insert(reward,xxxx)
							elseif type == 13 then  -- 副官轮盘抽奖记录
								local rewardTb =  FormatItem(v[3])
                				for m, n in pairs(rewardTb) do
                    				table.insert(reward, n)
                				end
							else
								for m,n in pairs(v[3]) do
									if n.se then
										n.se2=n.se
										n.se=nil
									end
									local rd=FormatItem(n)[1]
									table.insert(reward,rd)
								end
							end
						end
	                  local colorTb={nil,G_ColorYellowPro,nil}
	                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
	                end
	            end
		        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
		        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("aD_smallBg.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 100, 2, 1),getlocal("activity_customLottery_RewardRecode"),record,false,layerNum+1,function()end,true,10)
	        end
	    end
    	socketHelper:lotterylog_log_get(type,callback)
    end
    local imageName = "ac_common_img2.png"
    if btnPic then
    	imageName = btnPic
    end
    local historyItem=GetButtonItem6(imageName,historyHandler)
    historyItem:setAnchorPoint(ccp(0.5,0.5))
    historyItem:setPosition(sx,sy)

    local historyBtn = CCMenu:createWithItem(historyItem)
    historyBtn:setTouchPriority(-(layerNum-1)*20-5)
    historyBtn:setPosition(0,0)
    if type==11 then
	    bkg:addChild(historyBtn,10)
	else
		bkg:addChild(historyBtn)
	end

    local historyStr = getlocal("ac_Gqlh_log")
    if btnNameStr~=nil then
    	historyStr = btnNameStr
    end
    local historyLb = GetTTFLabel(historyStr,G_getLS(20,16))
    historyLb:setAnchorPoint(ccp(0.5,1))
    historyLb:setPosition(sx,sy-historyItem:getContentSize().height*0.5+10)
    if type~=11 then
    	bkg:addChild(historyLb)
	    -- historyLb:setColor(G_ColorGreen)
	else
		bkg:addChild(historyLb,10)
		historyLb:setPosition(sx,sy-historyItem:getContentSize().height*0.5)
	end
	if ptb and ptb.lbColor then
		historyLb:setColor(ptb.lbColor)
	end
	if ptb and ptb.lbPos then
		historyLb:setPosition(ptb.lbPos)
	end
	if ptb and ptb.scale then
		historyItem:setScale(ptb.scale)
		historyLb:setScale(ptb.scale)
	end
end

function G_addHistoryBtn2(type,bkg,layerNum,sx,sy,lbTb,btnPic,btnNameStr,isShow)
	if base.harmonyversion~=1 and isShow==nil then
		return
	end
	local function historyHandler()
        -- 添加抽奖记录
	    local function callback(fn,data)
	        local ret,sData = base:checkServerData(data)
			if ret==true then
		        local log = sData.data.report
		        if log==nil or log[1]==nil then
		            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
		            do return end
		        end

		        local function getNameStr(idx)
		        	if idx==0 then
		        		idx=1
		        	elseif isShow~=nil and idx==10 then
		        		idx=2
		        	end
		        	return lbTb[idx]
		        end

		        local record={}
	            if sData.data.report then
	                for k,v in pairs(sData.data.report) do
	                	local desc=getNameStr(v[2])
	                	if base.harmonyversion==1 then
		                	desc=getlocal("sh_activity_yxclt_multi",{v[5] or v[2]})
		                end
		                  reward={}
		                  if v[4] then
		                    table.insert(reward,FormatItem(v[4][1])[1])
		                  end
						for m,n in pairs(v[3]) do
							if n.se then
								n.se2=n.se
								n.se=nil
							end
							local rd=FormatItem(n)[1]
							table.insert(reward,rd)
						end
	                  local colorTb={nil,G_ColorYellowPro,nil}
	                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
	                end
	            end
		        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
		        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,layerNum+1,function()end,true,10)
	        end
	    end
	    if type==1 then
    		socketHelper:active_wanshengjiedazuozhan(callback)
    	elseif type==2 then
    		socketHelper:active_twohero(callback)
    	elseif type==3 then
    		socketHelper:soltmachine3(callback)
    	elseif type==4 then
    		socketHelper:active_jianianhua(callback)
    	elseif type==5 then
    		socketHelper:active_pjjnh(callback)
    	elseif type==6 then
    		socketHelper:active_equipsearch(callback)
    	elseif type==7 then
    		socketHelper:active_equipsearchii(callback)
    	elseif type==8 then
    		socketHelper:active_stormrocket(callback)
    	elseif type==9 then
    		socketHelper:active_moscowgamblinggai(callback)
    	elseif type==10 then
    		socketHelper:active_republichui(callback)
    	elseif type==11 then
    		socketHelper:ainlt_log(callback)
    	elseif type==12 then
    		socketHelper:jzzz_log(callback)
    	end
    end
    -- local historyBtn=LuaCCSprite:createWithSpriteFrameName("worldBtnadd.png",historyHandler)
    -- historyBtn:setAnchorPoint(ccp(0.5,0.5))
    -- historyBtn:setTouchPriority(-(layerNum-1)*20-5)
    -- historyBtn:setPosition(sx,sy)
    -- bkg:addChild(historyBtn,2)

    -- local historyLb = GetTTFLabel(getlocal("ac_Gqlh_log"),G_getLS(22,16))
    -- historyLb:setAnchorPoint(ccp(0.5,1))
    -- historyLb:setPosition(sx,sy-historyBtn:getContentSize().height*0.5+12)
    -- bkg:addChild(historyLb,2)
    -- historyLb:setColor(G_ColorGreen)

    local imageName = "worldBtnadd.png"
    if btnPic then
    	imageName = btnPic
    end
    local historyItem=GetButtonItem6(imageName,historyHandler)
    historyItem:setAnchorPoint(ccp(0.5,0.5))
    historyItem:setPosition(sx,sy)

    local historyBtn = CCMenu:createWithItem(historyItem)
    historyBtn:setTouchPriority(-(layerNum-1)*20-5)
    historyBtn:setPosition(0,0)
    bkg:addChild(historyBtn,2)

    local historyStr = getlocal("ac_Gqlh_log")
    if btnNameStr~=nil then
    	historyStr = btnNameStr
    end
    local historyLb = GetTTFLabel(historyStr,G_getLS(22,16))
    historyLb:setAnchorPoint(ccp(0.5,1))
    historyLb:setPosition(sx,sy-historyItem:getContentSize().height*0.5+10)
    bkg:addChild(historyLb,2)
    historyLb:setColor(G_ColorGreen)
    return historyItem
end

-- noRequest：不需要请求模块数据
function G_getModuleNumByItemId(itemTb,callFun,noRequest)
	local numTb={}

	local function getNum(item)

		if item.type=="p" then
			if item.equipId and item.id ~= 230 then
				return accessoryVoApi and accessoryVoApi:getBagNumForItem(item) or 0--配件
			else
				return bagVoApi:getItemNumId(item.id)--其他道具
			end
		elseif item.type=="h" and item.eType=="s" then
			return heroVoApi and heroVoApi:getBagNumForItem(item) or 0--将领魂魄
		elseif item.type=="aw" then
			if string.sub(item.key,1,2)=="af" then
				return alienWeaponVoApi and alienWeaponVoApi:getWeaponFragmentNumById(item.key) or 0
			elseif string.sub(item.key,1,2)=="aw" then
				return alienWeaponVoApi and alienWeaponVoApi:getWeaponVoById(item.key) and 1 or 0
			elseif string.sub(item.key,1,2)=="ap" then
				return alienWeaponVoApi and alienWeaponVoApi:getWeaponPropNumById(item.key) or 0
			elseif item.key == "y1" then
				return alienWeaponVoApi and alienWeaponVoApi:getWeaponResource() or 0
			elseif item.key == "exp" and alienWeaponVoApi then
				return alienWeaponVoApi:getExp()
			end
			
		elseif item.type=="am" and item.key~="exp" then
			return armorMatrixVoApi and armorMatrixVoApi:getEquipedNum2(item.key) or 0--方阵
	    elseif item.type=="o" then
	    	return tankVoApi and tankVoApi:getBagNumForItem(item) or 0--船
	    elseif item.type=="aj" and item.eType=="j" then
	    	return alienWeaponStoneVoApi and alienWeaponStoneVoApi:getBagNumForItem(item) or 0--宝石
	    elseif item.type=="pl" then
	    	return planeVoApi and planeVoApi:getBagNumForItem(item) or 0--飞机技能
	    elseif item.type=="ten" then
	    	if item.eType=="x" then
	    		return tenderVoApi and tenderVoApi:getMaterialNum(item.key) or 0--补给舰材料
    		elseif item.eType=="h" then
    			return tenderVoApi and tenderVoApi:getPropNumFromBag(item.key) or 0 --补给舰
    		end
	    elseif item.type=="badge" then
	    	if item.eType=="mf" then--徽章碎片
	    		return medalVoApi and medalVoApi:getBagNumForItem(item.key) or 0
	    	elseif item.eType=="mp" or item.eType=="ke" or item.eType=="bo" then--徽章材料
	    		return medalVoApi and medalVoApi:getBagNumForItem2(item.key) or 0
	    	end
	    elseif item.type=="se2" then
	    	return superEquipVoApi and superEquipVoApi:getBagNumForItem(item.key) or 0--补给舰材料
	    elseif item.type=="alienArms" then
	    	return alienArmsVoApi and alienArmsVoApi:getResNumFromBg(item.key) or 0--异形战略
	   	elseif item.type=="u" and (item.key=="gem" or item.key=="gems") then
	   		return playerVoApi:getGems()
	   	elseif item.type=="tac" then -- 战术组件
	   		if item.key=="exp" then
	   			return tacticalVoApi:getExp()
   			elseif item.eType=="r" then
   				return tacticalVoApi:getPropNumByType(item.key)
			elseif item.eType=="d" then
				return tacticalVoApi:getChipFragmentNumById(item.key)
			end
		elseif item.type=="boatskin" then -- 战舰涂装
			return boatSkinVoApi and boatSkinVoApi:getPropNumByKey(item.key)
		elseif item.type=="overload" then--飞机过载
			return planeOverLoadVoApi and planeOverLoadVoApi:getPropNumByKey(item.key)
		elseif item.type=="adj" then
			return heroAdjutantVoApi and heroAdjutantVoApi:getAdjutantNum(item.key)
		elseif item.type=="wardirect" then
			return warDirectorVoApi and warDirectorVoApi:getPropNumFromBag(item.key)
		elseif item.type=="at" then
			return aiTroopsVoApi:getAiNum(item.key)
		elseif item.type=="elite" then
			return eliteShipVoApi:getPropNum(item.key)
		elseif item.type=="minister" then
			return heroMinisterVoApi:getBagNum(item.key)
		elseif item.type=="aum" then
			if item.eType=="p" then
				return armyUniformVoApi:getPropList(item.key)
			elseif item.eType=="u" then
				return armyUniformVoApi:getUniformHasNum(item.key)
			else
				return 0
			end
		elseif item.type=="r" then
			return alienTechVoApi:getAlienResByType(item.key)
		elseif item.type=="airs" then
			return warAirShipStoreVoApi:getItemCount(item.key)
		elseif item.type=="formation" then
			return armyFormationVoApi:getItemCount(item.type, item.key)
		elseif item.type=="fd" then
			return acYrjVoApi:getAcItemNum(item.type, item.key)
		elseif item.type == "tenderTech" then
			return tenderTechVoApi:getPropNum(item.key)
		elseif item.type=="fhj" then
			return acFhjtbVoApi:getAcItemNum(item.type, item.key)
		elseif item.type == "ftlb" then
			return acFtlbVoApi:getPropNum(item.key)
		elseif item.type=="dinner" then
			local ownNum = 0
			if item.key == "p9" or item.key == "p10" or item.key == "p11" or item.key == "p12" then
			else
				ownNum = acAllianceDinnerVoApi:getAcItemNum(item.type, item.key)
			end
			return ownNum
		elseif item.type=="jszlg" then
			if item.key == "p98" or item.key == "p99" then
				return -1
			else
				return acJszlgVoApi:getAcItemNum(item.key)
			end
		elseif item.type=="kjjh" then
			return acBjkjjhVoApi:getAcItemNum(item.key)
		elseif item.type == "command" or item.type == "comd" then
			return coordinationCommandVoApi:getItemNum(item.key)
		elseif item.type=="zhp" and acZhpVoApi then
			return acZhpVoApi:getAcItemNum(item.key)
		elseif item.type == "stxd" and acStxdVoApi then
			return acStxdVoApi:getAcItemNum(item.key)
		elseif item.type == "zzft" and acZzftVoApi then
			return acZzftVoApi:getAcItemNum(item.key)
		elseif item.type == "lhdk" and acLhdkVoApi then
			return acLhdkVoApi:getAcItemNum(item.key)
		elseif item.type=="dmt" then
			if string.sub(item.key,1,1) == "f" then
				return dormitoryVoApi:getFragNum(item.key)
			elseif string.sub(item.key,1,1) == "d" then
				return dormitoryVoApi:getFurnNum(item.key)
			else
				return dormitoryVoApi:getPropNum(item.key)
			end
		elseif item.type == "hstqd" and item.key == "p1" then
			return acHstqdVoApi:getAcItemNum(item.key)
		elseif item.type == "zbbk" then
			return acZbbkVoApi:getAcItemNum(item.key)
		elseif item.type == "uniformTech" then
			return armyUniformTechVoApi:getItemNum(item.key)
		elseif item.type=="zjbp" and acZjbpVoApi:isOpen() == true then
			return acZjbpVoApi:getZjbpScore()
		elseif item.type == "warTech" then
			return warTechVoApi:getPropNum(item.key)
		elseif item.type == "me" then
			local itemKey = item.key
			local eType = item.eType
			if item.eType == "x" then
				itemKey = string.sub(itemKey, 1, -2)
				eType = "c"
			elseif item.eType == "z" then
				return -1
			end
			return warTaleVoApi:getItemNum(itemKey, eType)
		elseif item.type == "mecha" then
			if item.eType == "pr" then
				return mechaVoApi:getPrLeftCount(item.key)
			else
				return mechaVoApi:getStorePropList(item.key)
			end
		elseif item.type == "st" then
			if item.key == "exp3" then
				return strategyCenterVoApi:getSkillPoint(1)
			elseif item.key == "exp4" then
				return strategyCenterVoApi:getSkillPoint(2)
			end
		elseif item.type == "drt" then
			return dockRefitVoApi:getPropNum(item.key)
		elseif item.type == "cskf" and acCskfVoApi then
			return acCskfVoApi:getAcItemNum(item.key)
		elseif item.type == "ybtz" then
			return ybtzVoApi:getPropNum(item.key)
		elseif item.type == "lhgf" and acLhgfVoApi then
			return acLhgfVoApi:getPropNum(item.key)
		elseif item.type == "dxwj" and acDxwjVoApi then
			return acDxwjVoApi:getPropNum(item.key)
		elseif item.type == "xyc" and acXycVoApi then
			return acXycVoApi:getPropNum(item.key)
		elseif item.type == "shiparc" then
			return shipArcVoApi:getPropNum(item.key)
		elseif item.type == "spy" then
			return spyVoApi:getPropNum(item.key)
		elseif item.type == "g" and (item.key == "r1" or item.key == "p3" or item.key == "p4") and tankAdventureVoApi then
			return tankAdventureVoApi:getItemNum(item.key)
		elseif item.type == "hdsg" then
			return acHdsgVoApi:getPropNum(item.key)
		elseif item.type == "relic" then
			return relicVoApi:getPropNum(item.key)
		end
		print("no find....", item.type)
		return -1
	end

	local function callback()
		for kka,vva in pairs(itemTb) do
			numTb[kka]=getNum(vva)
		end

	    if callFun then
	    	callFun(numTb)
	    end
	end

	local tb1=itemTb[1]
	if noRequest == true then
		callback()
    elseif tb1.type=="p" and tb1.equipId and accessoryVoApi.dataNeedRefresh==true then
        accessoryVoApi:refreshData(callback)
    elseif tb1.type=="aj" and tb1.eType=="j" and alienWeaponStoneVoApi:checkFuncOpen()==true then 
    	alienWeaponStoneVoApi:requestInit(callback)
	elseif tb1.type=="pl" then --and planeVoApi:needInitData()==true
    	planeVoApi:planeGet(callback)
    elseif tb1.type=="ten" then
    	tenderVoApi:initData(callback)
    elseif tb1.type=="badge" then
    	medalVoApi:getInitData(callback,callback)
    elseif tb1.type=="alienArms" and alienArmsVoApi:isOpen() == true then
    	alienArmsVoApi:initData(callback)
    elseif tb1.type=="r" and alienArmsVoApi:isOpen() == true then
    	alienTechVoApi:getTechData(callback)
    elseif tb1.type=="boatskin" then
    	boatSkinVoApi:requestInitData(callback)
    elseif tb1.type=="overload" and planeOverLoadVoApi:checkIsOpen() == 1 then
    	planeOverLoadVoApi:planeOverLoadGet(callback)
    elseif tb1.type=="wardirect" and base.warDirectorSwitch==1 then
    	warDirectorVoApi:requestInitData(callback)
    elseif tb1.type=="elite" and eliteShipVoApi:isOpen() == true  then
    	eliteShipVoApi:refreshData(callback)
	elseif tb1.type=="minister" then
		if heroMinisterVoApi:isOpen() then
			heroMinisterVoApi:getInitData(callback)
		end
    elseif tb1.type=="aum" and base.armyUniformSwitch==1 then
		armyUniformVoApi:requestInit(callback)
	elseif tb1.type=="at" and AITroopsFleetVoApi:isOpen() == 1 then
		aiTroopsVoApi:refreshData(callback)
	elseif tb1.type=="airs" and warAirShipVoApi:checkSysOpen(false) == true then
		warAirShipVoApi:reqData(nil, callback, true)
	elseif tb1.type=="r" and base.alien == 1 then
		alienTechVoApi:getTechData(callback)
	elseif tb1.type=="tenderTech" and tenderTechVoApi:checkOpen() == true then
		tenderTechVoApi:refreshData(callback)
	elseif tb1.type=="dmt" and dormitoryVoApi:checkSysOpen() == true then
		dormitoryVoApi:refreshData(callback,true)
	elseif tb1.type=="uniformTech" and armyUniformTechVoApi:checkOpen(false) == true then
		armyUniformTechVoApi:requestInit(callback)
	elseif tb1.type=="me" and warTaleVoApi:isOpen() == true then
		warTaleVoApi:refreshData(callback,true)
	elseif tb1.type=="mecha" and mechaVoApi:checkOpen() == true then
		mechaVoApi:requestInitData(callback, true)
	elseif tb1.type=="drt" and dockRefitVoApi:checkOpen() == true then
		dockRefitVoApi:requestInitData(callback, true)
	elseif tb1.type=="spy" and spyVoApi:isOpen() == true then
		spyVoApi:initData(callback, true)
	elseif tb1.type=="relic" and relicVoApi:checkOpen() == true then -- 深海秘宝
		relicVoApi:requestGetData(callback, true)
	elseif tb1.type == "g" and (tb1.key == "r1" or tb1.key == "p3" or tb1.key == "p4") and tankAdventureVoApi then
		local acVo = activityVoApi:getActivityVo("gjwf")
		if acVo and activityVoApi:isStart(acVo) == true then
			tankAdventureVoApi:main(nil, callback, true)
		end
    else
        callback()
    end
end

function G_checkGem(costNum,tipStr,layerNum,callback,closeFun, pic, cacheStr)
	pic = pic or "PanelHeaderPopup.png"
	local function gotoChargeFun()
		if closeFun then
			closeFun()
		end
		G_goToDialog("gb",layerNum,true)
	end
	if playerVoApi:getGems()<costNum then
    	smallDialog:initSureAndCancle(pic, CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costNum}), nil, layerNum + 1)
    else
    	smallDialog:initSureAndCancle(pic, CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callback, getlocal("dialog_title_prompt"), tipStr , nil, layerNum + 1,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,cacheStr)
    end
end

function G_getDirectionSp(direction, isNew)
	local newStr=isNew and "new" or ""
	local arrowSP
	if direction==1 or direction==2 or direction==4 or direction==7 then
		arrowSP=CCSprite:createWithSpriteFrameName("arrow_direction_"..newStr..direction..".png")
	else
		local nameIndex=10-direction
		arrowSP=CCSprite:createWithSpriteFrameName("arrow_direction_"..newStr..nameIndex..".png")
		arrowSP:setRotation(180)
	end
	return arrowSP
end

--获取buff对应的buff描述详情(原warStatueVoApi:getBuffDesc)
function G_getBuffDesc(buffKey,buffValue,isTradeWar,ptb)
	local str={}
	local params = ptb or {}
	local buffId=buffKeyMatchCodeCfg[buffKey]
	if buffId and buffEffectCfg[buffId] then
		local cfg=buffEffectCfg[buffId]
		if buffKey=="first" or buffKey=="add" or buffKey=="armor" or buffKey=="arp" or buffKey=="talentSkill" then --先手值和带兵量是数字不是百分比
			str={getlocal(cfg.name),buffValue}
		else
			str={getlocal(cfg.name),(buffValue*100).."%"}
		end
		if isTradeWar == true then
			str[1] = getlocal("tradeWar_buffName_head") .. str[1]
		end
		if params.isSkillValueBuff == 1 then
			str={getlocal("asSkin_lb_techAtt", {getlocal(cfg.name)}),(buffValue*100).."%"}
		end
	elseif isTradeWar == true then
		str={getlocal("tradeWar_buffName_"..buffKey),(buffValue*100).."%"}
	end
	return str
end

--n个图标居中对齐，获得起始坐标
function G_getCenterSx(totalW,iconW,len,midW)
	return (totalW-(iconW+midW)*(len-1))*0.5
end

-- 展示别人部队之前，需要先存储临时部队
function G_saveBeforeDisplayOther(troopType)
	local fleetInfo=tankVoApi:getTanksTbByType(troopType)
    local hero=nil
    if heroVoApi:isHaveTroops()==true then
        local heroList=heroVoApi:getTroopsHeroList()
        hero=heroVoApi:getBindFleetHeroList(heroList,fleetInfo,troopType)
    end
    local equipId = superEquipVoApi:getTmpEquip()
    local planePos=planeVoApi:getTmpEquip()
    local equipSkillStr=redEquipVoApi:getTmpEquipSkill()
    local troop = {}
    troop.troops = fleetInfo
    troop.hero = hero
    troop.equip = equipId
    troop.plane = planePos
    troop.sequipSkill = equipSkillStr
    return troop
end

function G_getTaskName(taskType,param,addStr,isOne)
	if addStr==nil then
		addStr=""
	end
	local taskName="activity_chunjiepansheng_" .. taskType .. "_title"
	if taskType=="gb" and #param>1 then
        taskName="activity_fqdzz_list_gb"
    end
	if taskType == "jj3" or taskType == "jj4" or taskType == "jj5" or taskType == "jj6" then
		taskName = "ac_jjry_task_" .. taskType
	end
    if (taskType=="gs" or taskType=="lh" or taskType == "xy") and #param>1 then
        param={param[2]}
    end
	if taskType=="sd" then
		if param[2] == "1" then
			param[1] = getlocal("activity_chunjiepansheng_param")
			param[2] = ""
		else
			local temp = getlocal("ac_redbagback_lb3",{param[1],param[2]})
			param[1] = ""
			param[2] = temp
		end
	end
	if taskType=="cj3" and param[2] then
		if param[2] == "r1" then
			param[2] = getlocal("award_1")
		elseif param[2] == "r2" then
			param[2] = getlocal("award_2")
		elseif param[2] == "r3" then
			param[2] = getlocal("award_3")
		elseif param[2] == "r4" then
			param[2] = getlocal("award_4")
		elseif param[2] == "gold" then
			param[2] = getlocal("award_5")
		end
	end
	if taskType=="hf" and param ~= nil and  #param>1 then
		if param[2] == 1001 then
			taskName = "activity_chunjiepansheng_pjlxlb_title"
		end
	end
	if taskType=="sc" and param[3] then
		taskName="activity_chunjiepansheng_" .. taskType .. param[3] .. "_title"
		if param[4] then
			taskName="activity_chunjiepansheng_" .. taskType .. param[3] .. "_title2"
		end
	end
	if taskType == "sz" then
		taskName="activity_chunjiepansheng_sz_title"
	end
	if taskType=="jg" and param ~= nil and  #param>1 then
		local x = param[1]
		param[1] = param[2]
		param[2] = x
	end
	if param and param[3] and param[3] == "hllx" then
		taskName = "ac_hllx_task_" .. taskType .. "_des"
		if param[4] and param[5] then
			param[3] = param[4]
			param[4] = param[5]
		end
	end

	if taskType == "drtw" or taskType == "drtu" or taskType == "drtp" or taskType == "drta" then
		param[1] = getlocal("dockRefit_weaponName_" .. param[1])
	end

	if taskType == "drtl" or taskType == "drtj" or taskType == "drtx" then
		param[1] = getlocal("plane2_color_" .. param[1])
	end

	local titleStr=getlocal(taskName,param)..addStr

	if isOne then
		titleStr=string.gsub(titleStr, "/{2}", "")
	end
	return titleStr
end

--n个图标居中对齐，获得起始坐标
function G_getCenterSx(totalW,iconW,len,midW)
	return (totalW-(iconW+midW)*(len-1))*0.5
end
-- 通过 a10035 获取到 10035 的配置
function G_getFleetCfgByKey(key)
	return tankCfg[tonumber(RemoveFirstChar(key))]
end

-- 通过 a10035 获取到 10035 的配置
function G_getFleetCfgById(id)
	return tankCfg[id]
end

function G_checkIsSameNumber(n1,n2)
	if tonumber(n1)==tonumber(n2) then
		return true
	else
		return false
	end
end

function G_checkIsSameString(s1,s2)
	if tostring(s1)==tostring(s2) then
		return true
	else
		return false
	end
end

-- 获取舰队名称
function G_getFleetName(key)
	local id = nil
	if type(key)=="string" then
		id = tonumber(RemoveFirstChar(key))
	else
		id = key
	end
	local cfg = tankCfg[id]
	if cfg then
		return getlocal(cfg.name)
	else
		return ""
	end
end

-- 各种任务需要跳转的，问天隽要任务类型即可使用
function G_taskGoToDialog(taskType)
	G_closeAllCommonDialog()
	if taskType=="z1" then
		allianceDomainVoApi:goToMyAllianceDomain()
	elseif taskType=="z2" then
		G_goAllianceFunctionDialog("alliance_help",3)
	elseif taskType=="z3" then
		allianceDomainVoApi:goToMyAllianceDomain()
	elseif taskType=="z4" then
		allianceDomainVoApi:goToMyAllianceDomain()
	elseif taskType=="z5" then
		G_goToDialog("ad",3)
	elseif taskType=="z6" then
		G_goToDialog("jf",3)
	elseif taskType=="z7" then
		G_goToDialog("rr",3)
	elseif taskType=="z8" then
		G_goToDialog("jc",3)
	elseif taskType=="z9" then
		G_goToDialog("jc",3)
	elseif taskType=="z10" then
		G_goToDialog("jc",3)
	elseif taskType=="z11" then
		G_goToDialog("mb",3)
	elseif taskType=="z12" then
		alienArmsVoApi:showTowerHelloDialog(3)
	elseif taskType=="z13" then
		G_goToDialog2New("superEquip",3,nil,1)
		superEquipVoApi:showEquipMasterListDialog(4)
	elseif taskType=="z14" then
		G_goToDialog("pj",3)
	elseif taskType=="z15" then
		G_goToDialog("du",3)
	end
end

function G_dayin2(tb)
	for k,v in pairs(tb) do
    	print("k=",k)
    	if type(v)=="table" then
        	for kk,vv in pairs(v) do
        		print("kk=",kk)
        		if type(vv)=="table" then
	        		for kkk,vvv in pairs(vv) do
	        			print("kkk=",kkk)
			        end
			   	else
			   		print("vv===",vv)
			    end
	        end
	    else
	    	print("v==",v)
       	end
    end
end

function G_showSirenUseItemPanel(layerNum, pid, callFun)
	require "luascript/script/game/scene/gamedialog/activityAndNote/useMedalBoxDialog"
	local sd=useMedalBoxDialog:new()
	local td=sd:init(layerNum, pid, callFun)
end

--徽章宝箱加放大镜显示
function G_showMedalDetail(pid,icon,btnTb,layerNum)
	if btnTb==nil then
		btnTb={{name=getlocal("confirm"),tag=tonumber(pId),callback=function()end}}
	end
	local cfg=badgeCfg.boxList[pid]
	local function  showDisplayDialog()
		local titleStr=getlocal(cfg.name)
		local desStr=getlocal(cfg.description)
		local rdTb=FormatItem(badgeCfg.reward[cfg.pool].pool, true, true)
		bagVoApi:showPropDisplaySmallDialog(layerNum,rdTb,titleStr,desStr,btnTb)
	end
	local touchSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)

	local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
	fangdajinSp:setAnchorPoint(ccp(0,0))
	fangdajinSp:setScaleX(-1)
	fangdajinSp:setPosition(fangdajinSp:getContentSize().width+2,2)
	icon:addChild(fangdajinSp,2)
	
	touchSp:setTouchPriority(-(layerNum-1)*20-3)
	touchSp:setAnchorPoint(ccp(0.5,0.5))
	touchSp:setPosition(icon:getContentSize().width*0.5,icon:getContentSize().height*0.5)
	touchSp:setOpacity(0)
	icon:addChild(touchSp,2)
end

function G_showOverDialog()
    local function getPid()
        local thetmpTb={}
        thetmpTb["action"]="getChannel"
        local thecjson=G_Json.encode(thetmpTb)
        local thechannelid = G_accessCPlusFunction(thecjson)
        local channelID
        if thechannelid~=nil and thechannelid~="" then
            if string.find(thechannelid,"_") ~=nil then
                channelID=Split(thechannelid,"_")[1]
            else
                channelID=thechannelid
            end
        end
        return channelID or "nil"
    end

    local isXY=G_curPlatName()=="9003075"
    local isKY=G_curPlatName()=="9003079"
    local isAZ=G_curPlatName()=="9003001" and getPid()=="19"
    local isLW=G_curPlatName()=="9003001" and getPid()=="46"
    local isTest=false
    if isXY or isKY or isAZ or isLW or isTest then
        local platType=""
        if isXY then
            platType="xy"
        elseif isKY then
            platType="ky"
        elseif isAZ then
            platType="az"
        elseif isLW then
            platType="lw"
        end
        local platName=getlocal("game_over_tips_title_"..platType)
        local platDesc=getlocal("game_over_tips_desc_"..platType)

        require "luascript/script/game/gamemodel/note/noteVo"
        require "luascript/script/game/scene/gamedialog/activityAndNote/gameOverTipDialog"
        local vo = noteVo:new()
        vo.title=getlocal("game_over_tips_title",{platName})
        local desStr=getlocal("game_over_tips_desc",{platName,platDesc})
        vo.des=string.gsub(desStr,"(@)","#")
        vo.st=1
        local dd = gameOverTipDialog:new(vo)
        local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("note"),false,50);
        sceneGame:addChild(vd,50)
    end

end

function G_setCache(key,str)
	local cacheStr=playerVoApi:getUid()..key
	if G_checkShow3kModeBtn() == true then
		cacheStr = "k"..cacheStr
	end
	print("set cache......", key, cacheStr, str)
	CCUserDefault:sharedUserDefault():setStringForKey(cacheStr,str)
    CCUserDefault:sharedUserDefault():flush()
end

function G_getCache(key)
	local cacheStr=playerVoApi:getUid()..key
	if G_checkShow3kModeBtn() == true then
		cacheStr = "k"..cacheStr
	end
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheStr)
	-- print("get cache......", key, cacheStr, str)
	return str
end

-- 获取平台充值档位，给充值不给钻活动特殊用
function G_getMoney_ac(idx)
	if (G_curPlatName()=="9005001" or G_curPlatName()=="9005002") and (idx==0 or idx==7) then
		local money_ger={EUR={"9.99"},EUR_DE={"9.99"},GBP_GB={"8.99"},CHF_CH={"9.00"},MXN_MX={"179.00"},USD_AR={"8.99"},EUR_ES={"9.99"},EUR_GBP={"8.99"}}
		return money_ger[GetMoneyName()] and money_ger[GetMoneyName()][1] or "9.99" --德国新加了一档
	elseif (G_curPlatName()=="9012001" or G_curPlatName()=="9012002") and (idx==0 or idx==7) then
		
	else
		local payCfg=G_getPayCfg("platCfgStoreCfg")
		local moneyTb = payCfg.money[GetMoneyName()]
		return moneyTb[7-idx] or 0
	end
end

-- 获取平台充值钻石数，给充值不给钻活动特殊用
function G_getGold_ac(idx)
	if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" then
		return 0
	else
		local payCfg=G_getPayCfg("platCfgStoreCfg")
		return payCfg.gold[7-idx] or 0
	end
end

function G_goZeroPay(idx,parStr,layerNum)
	print(idx)
	print(parStr)
	if G_curPlatName()=="0" then
		print("G_curPlatName()==\"0\"")
	elseif G_isZeroPay() then
		print("G_isZeroPay()")
        local olderStr=""
        if G_isGermony() then
        	local xIdx=idx
        	if idx==3 then
	            xIdx=4
	        elseif idx==4 then
	            xIdx=5
	        elseif idx==5 then
	            xIdx=6
	        elseif idx==6 then
	            xIdx=7
	        elseif idx==7 then
	            xIdx=3
	        end
			if xIdx > 9 then
				olderStr="tk_gold_2"..xIdx
			else
				olderStr="tk_gold_20"..xIdx
			end
        elseif G_curPlatName()=="9012001" or G_curPlatName()=="9012002" then
        	olderStr = G_getMoney_us(idx).id
        end
        vipVoApi:gotoRecharge_forGer(olderStr, tostring(parStr))
    else
		print("else")
        vipVoApi:gotoRecharge(7-idx,layerNum,nil,nil,tostring(parStr))
    end
end

-- 充值不给钻的活动，是否0钻
function G_isZeroPay()
	if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" then
		return true
	else
		return false
	end
end

-- 充值不给钻的活动，显示规则
function G_isShowZeroPay(type)
	if type=="zglb" or type=="ryml" or type=="qghd" then
		if G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" then
	        return false -- 北美包直有ios和goole包显示
	    elseif G_curPlatName()=="9005047" then
	        return false -- 德国包直有ios和goole包显示
	    elseif G_curPlatName()=="9005001" and G_Version<22 then
	        return false -- 德国包ios直有新包显示
	    end
    end
    return true
end

function G_addPhotoCommon(params,center,zorder,photoTouch)

	local childNum = 1
	if zorder then
		childNum = zorder
	end
    local posTb = {ccp(params.posX+params.headWidth/2,params.posY-params.headWidth/2),ccp(params.posX,params.posY)}
    if center then
    	posTb = {ccp(params.posX,params.posY),ccp(params.posX-params.headWidth/2,params.posY+params.headWidth/2)}
    end

	local photoBg
    if photoTouch and type(photoTouch) == "function" then
        photoBg = LuaCCSprite:createWithSpriteFrameName("unionDrill_picBg.png", photoTouch)
        if params.layerNum then
            local touchNum = params.touchNum or 3
            photoBg:setTouchPriority(- (params.layerNum - 1) * 20 - touchNum)
        end
    else
        photoBg = CCSprite:createWithSpriteFrameName("unionDrill_picBg.png")
    end
    photoBg:setScale((params.headWidth)/photoBg:getContentSize().height)
    photoBg:setAnchorPoint(ccp(0.5,0.5))
    photoBg:setPosition(posTb[1].x,posTb[1].y)
    params.parent:addChild(photoBg,childNum)
    
    local photoSp = playerVoApi:getPlayerPhotoSpById(params.pic)
    photoSp:setScale((params.headWidth)/photoSp:getContentSize().height)
    photoSp:setAnchorPoint(ccp(0.5,0.5))
    photoSp:setPosition(posTb[1].x,posTb[1].y)
    params.parent:addChild(photoSp, childNum+1)

    local photoBoxSp,addSp =  playerVoApi:createPhotoOthers({params.border,params.add},posTb,params.headWidth,3,params.parent,"unionDrill_picBoxBg.png",nil)

    return photoBg,photoSp,photoBoxSp,addSp
end

function G_findBuffData(buffId)
	local function getNewBuff(bid, rateTb, rateNum)
		local parmLen=0
		for k,v in pairs(hxbuffCfg.paraList) do
			if v.buffid==bid then
				parmLen=#v.rate
			end
		end

		local parmTb={}
		for i=1,parmLen do
			local num=rateTb and rateTb[i] or 0
			table.insert(parmTb, G_hcBuff(buffId, num, rateNum))
		end

		local cfg={buffId=bid, rate=parmTb}
		return cfg
	end

	-- 有种情况，两个buff相同，只是参数数量不一样，做个处理
	-- 第一个是多个参数，第二个是一个参数
	local tb={{"b5","b26"}, {"b14","b32"}, {"b6","b33"}, {"b4","b34"}}
	local cfg=nil
	for k,v in pairs(tb) do
		if buffId==v[1] or buffId==v[2] then
			local cfg1=G_findBuffData2(v[1])
			local cfg2=G_findBuffData2(v[2])
			if cfg2==nil then
				cfg=cfg1
			else
				cfg=getNewBuff(v[1], cfg1 and cfg1.rate, cfg2.rate)
			end
		end
	end

	return cfg or G_findBuffData2(buffId)
end

function G_findBuffData2(buffId)

	local function computeRate(newCfg,tmpCfg)
		if newCfg==nil then
			newCfg = tmpCfg
		else
			-- G_dayin(newCfg)
			-- G_dayin(tmpCfg)
			if type(tmpCfg.rate)=="table" then
				for k,v in pairs(tmpCfg.rate) do
					newCfg.rate[k]=G_hcBuff(buffId, newCfg.rate[k], tmpCfg.rate[k])
				end
			else
				newCfg.rate=G_hcBuff(buffId, newCfg.rate, tmpCfg.rate)
			end
		end
		return newCfg
	end

	require "luascript/script/config/gameconfig/hxbuffCfg"
	local hxCfg=G_clone(hxbuffCfg)
	local bcfg=nil
	-- 只支持单个buff
	if base.sqhxBuff[1] and base.serverTime<base.sqhxBuff[2] then
		local buffCfg=hxCfg.paraList[base.sqhxBuff[1]]
		if buffId==buffCfg.buffid then
			bcfg=G_clone(buffCfg)
		end
	end

	if #base.allBuff>0 then
		local tmpCfg = nil
		-- 支持多个buff
		for k,v in pairs(base.allBuff) do
			local buffCfg=hxCfg.paraList[v.id]
			if buffCfg and buffId==buffCfg.buffid and base.serverTime<v.et then
				if tmpCfg==nil then
					tmpCfg=G_clone(buffCfg)
				elseif buffCfg.priority>tmpCfg.priority then
					tmpCfg=G_clone(buffCfg)
				end
			end
		end
		if tmpCfg then
			bcfg = computeRate(bcfg,tmpCfg)
		end
	end

	-- 需要新增buff模块，只需要往buffList里面添加就行了
	local buffList = {}
	-- 内政官buff
	table.insert(buffList,base.ministerBuff)
	-- -- 海域科技buff，登录的时候同步数据
	table.insert(buffList,base.domainTechBuff)

	-- 小试牛刀活动带的buff
	local xsndVo = activityVoApi:getActivityVo("xsnd") -- 小试牛刀
	if xsndVo~=nil and activityVoApi:isStart(xsndVo) and xsndVo.acCfg and xsndVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() >= xsndVo.acCfg.levelLimit and xsndVo.acCfg.buffList then
		local buffTb = {}
		for k, v in pairs(xsndVo.acCfg.buffList) do
			table.insert(buffTb, {id=v.bid, v=v.value})
		end
		table.insert(buffList, buffTb)
	end

	--欢迎归队buff
	if acHygdVoApi then
		local vo=acHygdVoApi:getAcVo()
    	local cfg = acHygdVoApi:getCfg()
		if vo and vo.activeSt and vo.activeEt and base.serverTime < vo.activeEt and base.serverTime > vo.activeSt and cfg and cfg.buffList then
			local buffTb = {}
			for k, v in pairs(cfg.buffList) do
				table.insert(buffTb, {id=v.bid, v=v.value})
			end
			table.insert(buffList, buffTb)
		end
	end

	-- 领地玩法自身的一些buff
	if mechaGameVoApi:checkOpen(false) == true then
		table.insert(buffList,mechaGameVoApi:getBuffData())
	end

	if warAirShipVoApi:checkSysOpen(false) == true then
		table.insert(buffList,warAirShipVoApi:getAllBuffTb())
	end

	-- 军阵buff
	if armyFormationVoApi:checkSysOpen() == true then
		local AFBuffTb = armyFormationVoApi:getBuffTb()
		table.insert(buffList, AFBuffTb)
	end

	-- 天梯科技buff
	if warTechVoApi:checkOpen(false) == true then
		local WTBuffTb = warTechVoApi:getBuffTb()
		table.insert(buffList, WTBuffTb)
	end

	require("luascript/script/game/gamemodel/activity/acSjhx2VoApi")
	local vo = acShjx2VoApi:getAcVo()
	if vo and vo.ab and vo.buffTime and vo.buffTime > base.serverTime then
		local buffTb = {id=vo.ab[1],v=vo.ab[2]}
		if vo.ab[1] == "b4" or vo.ab[1] == "b5" or vo.ab[1] == "b6" or vo.ab[1] == "b9" then
			buffTb.v = {vo.ab[2],vo.ab[2],vo.ab[2],vo.ab[2],vo.ab[2]}
		end
		table.insert(buffList,{buffTb})
	end

	-- 军团演习buff
	require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
	if seaDrillWarVoApi then
		local buff = seaDrillWarVoApi:getData("buff")
		local buffTb = {}
		if buff then
			for k,v in pairs(buff) do
				local buff1 = {}
				buff1.id = k
				buff1.v = v[3]
				if v[2] > base.serverTime then
					table.insert(buffTb,buff1)
				end
			end
			table.insert(buffList,buffTb)
		end
	end

	for kk,vv in pairs(buffList) do
		-- local tmpCfg=nil
		for k,v in pairs(vv) do
			if v.id==buffId then
				local tmpCfg={buffId=v.id, rate=v.v}
				bcfg = computeRate(bcfg,tmpCfg)
			end
		end
	end
	return bcfg
end

function G_hcBuff(buffId, rateNum1, rateNum2)
	local rateNum=rateNum1+rateNum2

	if buffId == "b100_1" or buffId == "b100_2" or buffId == "b100_4" or buffId == "b100_8" then
		buffId = "b100"
	elseif buffId == "b101_1" or buffId == "b101_2" or buffId == "b101_4" or buffId == "b101_8" then
		buffId = "b101"
	elseif buffId == "b102_1" or buffId == "b102_2" or buffId == "b102_3" or buffId == "b102_4" or buffId == "b102_5" then
		buffId = "b102"
	end
	local buffType=hxbuffCfg.buffList[buffId].buffType
	if buffType==1 then
		rateNum=1-(1-rateNum1)*(1-rateNum2)
	end
	return rateNum
end

function G_isShowChat(type)
	if base.ltkg and base.ltkg==1 then
		return false
	end
	return true
end

-- 检查是否有空白字符
function G_isCheckStr(str)
	-- local len = #str;
 --    local left = len;
 --    local cnt = 0;
 --    local arr={0,0xc0,0xe0,0xf0,0xf8,0xfc};
 --    while left ~= 0 do
 --        local tmp=string.byte(str,-left);
 --        local i=#arr;
 --        while arr[i] do
 --            if tmp>=arr[i] then 
 --                left=left-i;
 --                break;
 --            end
 --                i=i-1;
 --        end
 --        cnt=cnt+1;
 --    end
    
 --    print(len, cnt, "...")
 --    local lb=GetTTFLabel(str, 1)
 --    local lbw=lb:getContentSize().width
 --    local hasNull=lbw<cnt
    
 --    return hasNull
 	return false
end

-- 分解道具获得奖励预览小面板 通用的
-- itemTb：获得的奖励
-- saleCallback：处理分解的逻辑方法
function G_showBulkSaleReward(layerNum,itemTb,saleCallback,sellNum)
	require "luascript/script/game/scene/gamedialog/warDirector/showSaleRewardSD"
    local td=showSaleRewardSD:new()
    td:init(layerNum,saleCallback,itemTb,sellNum)
end

function G_addWarTacticIcon(tacticsType,layerNum,parent,zOrder,posX,posY,priority)
	local function showTacticsDialog()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/warTacticsSDialog"
        local sd=warTacticsSDialog:new(tacticsType)
        sd:init(layerNum)
    end
    local tacticsBar = LuaCCSprite:createWithSpriteFrameName("warTactics_enter.png",showTacticsDialog)
    tacticsBar:setTouchPriority(priority)
    tacticsBar:setAnchorPoint(ccp(0,0.5))
    tacticsBar:setPosition(ccp(posX,posY))
    parent:addChild(tacticsBar,zOrder)
    return tacticsBar
end

function G_updateWarTacticIcon(tacticsBar,tacticsType)
    if tacticsBar then
        local tipIcon = tolua.cast(tacticsBar:getChildByTag(1),"CCSprite")
        if G_warTactics[tacticsType] == nil or G_warTactics[tacticsType] == 1 then
            if tipIcon == nil then
                tipIcon = CCSprite:createWithSpriteFrameName("IconTip.png")
                tipIcon:setAnchorPoint(ccp(0.5,0.5))
                tipIcon:setScale(0.8)
                tipIcon:setPosition(ccp(tacticsBar:getContentSize().width-6,tacticsBar:getContentSize().height-18))
                tacticsBar:addChild(tipIcon,1)
                tipIcon:setTag(1)
            end
        else
            if tipIcon then
                tipIcon:removeFromParentAndCleanup(true)
                tipIcon = nil
            end
        end
    end
end

function G_getHxBuffRateByIndex(bIndex)
	require "luascript/script/config/gameconfig/hxbuffCfg"
	local buffCfg=hxbuffCfg.paraList[bIndex]
	if type(buffCfg.rate) == "table" then
		return buffCfg.rate[1] * 100
	end
	return buffCfg.rate * 100
end

function G_getHxBuffName(bIndex)
	require "luascript/script/config/gameconfig/hxbuffCfg"
	local buffCfg=hxbuffCfg.paraList[bIndex]
	local paramTb={}
	local function getResName(ptb)
		local str1=getlocal("ac_sqhx_lb2",{getlocal("metal"), ptb[1]*100})
		local str2=getlocal("ac_sqhx_lb2",{getlocal("oil"), ptb[2]*100})
		local str3=getlocal("ac_sqhx_lb2",{getlocal("silicon"), ptb[3]*100})
		local str4=getlocal("ac_sqhx_lb2",{getlocal("uranium"), ptb[4]*100})
		local str5=getlocal("ac_sqhx_lb2",{getlocal("money"), ptb[5]*100})
		local totalStr=str1..","..str2..","..str3..","..str4..","..str5
		return totalStr
	end
	if buffCfg.buffid=="b9" then
		local cfg=buildingCfg[buffCfg.building]
		paramTb={getlocal(cfg.buildName), getResName(buffCfg.rate)}
	elseif buffCfg.buffid=="b4" or buffCfg.buffid=="b5" or buffCfg.buffid=="b6" or buffCfg.buffid=="b14" then
		paramTb={getResName(buffCfg.rate)}
	elseif buffCfg.buffid=="b19" or buffCfg.buffid=="b20" then
		paramTb={buffCfg.rate}
	elseif buffCfg.buffid=="b93" then
		paramTb={buffCfg.rate}
	else
		paramTb={buffCfg.rate*100}
	end
	local buffName=getlocal("buff_name_"..buffCfg.buffid, paramTb)
	return buffName
end

-- 获取序列帧动画
-- centerIdx : 中间帧静止
function G_getImageSequenceAnimate(pic,firstIdx,endIdx,perUnit,repeatFlag,addSameFrame,centerIdx)
	local acArr=CCArray:create()
	local endIdxTmp = endIdx
	if addSameFrame then
		endIdxTmp = endIdxTmp + addSameFrame
	end
    for kk=firstIdx,endIdxTmp do
        local nameStr
        if addSameFrame then
	    	if centerIdx then
	    		if kk > centerIdx then
	    			if (kk - centerIdx) <= addSameFrame then
			    		nameStr = pic .. centerIdx .. ".png"
			    	else
			    		nameStr = pic .. (kk - addSameFrame) .. ".png"
			    	end
		    	else
		    		nameStr = pic..kk..".png"
		    	end
	    	else
	    		nameStr = pic..(kk <= endIdx and kk or endIdx)..".png"
	    	end
        else
        	nameStr = pic..kk..".png"
        end
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        acArr:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(acArr)
    animation:setDelayPerUnit(perUnit or 0.07)
    local animate = CCAnimate:create(animation)
    local repeatForever = nil
    if repeatFlag==true then
    	repeatForever = CCRepeatForever:create(animate)
    end
    return repeatForever or animate
end

-- 获取动作序列
function G_getActionSequence(actionList)
	local acArr = CCArray:create()
	for k,v in pairs(actionList) do
		acArr:addObject(v)
	end
    local seq = CCSequence:create(acArr)
    return seq
end

-- 获取同时动作
function G_getActionSpawn(actionList)
	local acArr = CCArray:create()
	for k,v in pairs(actionList) do
		acArr:addObject(v)
	end
    local spawn = CCSpawn:create(acArr)
    return spawn
end

function G_requireLua(path)
	local m=require("luascript/script/"..path)
	return m
end

function G_getNewDialogBg2(size,layerNum,callback,titleStr,titleSize,titleColor,fontType)
	local function touchHandler()
		if callback then
			callback()
		end
	end
	local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266,60,2,1),touchHandler)
	dialogBg:setContentSize(size)
	dialogBg:setTouchPriority(-(layerNum-1)*20-1)
    
    if titleStr then
    	local titleBg=CCSprite:createWithSpriteFrameName("cell_header_green.png")
		titleBg:setPosition(size.width/2,size.height)
		dialogBg:addChild(titleBg)
		local titleLb=GetTTFLabelWrap(titleStr,titleSize or G_getLS(25,22),CCSizeMake(titleBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,fontType)
		titleLb:setPosition(getCenterPoint(titleBg))
		titleLb:setColor(titleColor or G_ColorWhite)
		titleBg:addChild(titleLb)
    end

    return dialogBg,lineSp1,lineSp2
end

--设置混合模式
function G_setBlendFunc(sprite, src, dst)
	if sprite == nil then
		do return end
	end
	local blendFunc = ccBlendFunc:new()
	blendFunc.src = src or GL_ONE
	blendFunc.dst = dst or GL_ONE
    sprite:setBlendFunc(blendFunc)
end

--根据充值档位返回价格，获得钻石数以及货币类型
function G_getPriceBySection(section)
	if section>6 then
		local cfg=vipVoApi:gotoRecharge_forZeroPay(section, nil, true)[section]
		return cfg.rmb, cfg.gold, "RMB"
	else
		section = tonumber(playerCfg.recharge.indexSort[section])
	    --根据充值档位section换算成具体金额mPrice以及可得钻石数gold
	    local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
	    if tmpStoreCfg==nil then
	        tmpStoreCfg=localCfg
	    end
	    local mPrice=tmpStoreCfg["money"][GetMoneyName()][section]
	    local gold = tmpStoreCfg["gold"][section]
	    local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
	    if tonumber(mPrice) == math.floor(tonumber(mPrice)) then
		    return math.floor(tonumber(mPrice)),gold,mType
		end
	    return tonumber(mPrice),gold,mType
	end
end

--是否拥有某充值档位的返利卡
function G_checkIfHadRebateProp(chargeIndex)
	require "luascript/script/config/gameconfig/rebateCfg"
	local propTb = rebateCfg[chargeIndex]
	if propTb and SizeOfTable(propTb) > 0 then
		for k,v in pairs(propTb) do
			if v and bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v))) > 0 then
				return true,v
			end
		end
	end
	return false
end


function G_log(...)
	if false then
		print("log......")
		print(...)
	end
end

-- 加速小面板
-- spType--加速类型(建筑加速/科技加速/生产加速/改造加速/海域战争建筑加速/海域战争行军加速/超时空补给品生产加速)
-- spType1--若加速类型是建筑加速，这里是建筑id；若加速类型是科技加速，这里是科技id；若加速类型是生产加速，这里是舰船类型。
-- 如果加速逻辑需要特殊化处理，则传callback，否则不用传使用统一逻辑
-- disposeCallBack 注销的时候回调
function G_showSpeedUpPropSD(layerNum,spType,spType1,upgradeCallBack,disposeCallBack,isTenderExt)
	if G_speedUpSmallDialog then
        G_speedUpSmallDialog:close()
        G_speedUpSmallDialog = nil
    end
    require "luascript/script/componet/speedUpPropSmallDialog"
    G_speedUpSmallDialog=speedUpPropSmallDialog:new(spType,spType1,upgradeCallBack,disposeCallBack,isTenderExt)
    G_speedUpSmallDialog:init(layerNum)
end

-- 显示文字信息小面板(tableView,支持某一条文字颜色变色)
function G_showInfoTvSmallDialog(layerNum,strTb,colorTb,sizeHeight)
	require "luascript/script/componet/commonInfoTvSD"
    local td=commonInfoTvSD:new()
    td:init(layerNum,strTb,colorTb,sizeHeight)
end

-- 卸载已经require的文件
function G_removeRequiredByName(preName)
    for key, _ in pairs(package.preload) do
        if string.find(tostring(key), preName) == 1 then
            package.preload[key] = nil
        end
    end
    for key, _ in pairs(package.loaded) do
        if string.find(tostring(key), preName) == 1 then
            package.loaded[key] = nil
        end
    end
end

-- 获取文本的高度
function G_getStrTbH(strTb, lbW, fSize)
	local totalH=0
	for k,v in pairs(strTb) do
		local wLb = GetTTFLabelWrap(v,fSize,CCSizeMake(lbW,0),"center",kCCVerticalTextAlignmentTop)
		totalH=totalH+G_getH(wLb)
	end
	return totalH
end

-- 检查是否需要添加buff
function G_addBuff(buffId)
	local buffData = G_findBuffData(buffId)
    if buffData then
        return buffData.rate
    end
    return nil
end

-- 检查ai能量图的buff
function G_getAiBuff(buffId)
	if acAinltVoApi then
		return acAinltVoApi:getBuffCfg(buffId)
	end
	return nil
end

-- 获取本周几的零点时间戳
-- weekIdx：0~6 周日~周六
function G_getWeekDayZeroTime(weekIdx)
	-- 今天是周几 （1~7）
	local todayWeek = G_getFormatWeekDay(base.serverTime)
	-- 上周日的零点时间戳
	local sunDayZero = G_getWeeTs(base.serverTime - (todayWeek * 86400))
	-- 需要的周几
	return G_getWeeTs(sunDayZero + (weekIdx * 86400))
end

-- 检查攻打的坐标是否有效，无效坐标将海岛数据发给后端记录日志
function G_checkAttackPosInvalid(targetid, land)
	if targetid and targetid[1] == 0 and targetid[2] == 0 then
		local function requestCallBack(fn,data)
	        base:checkServerData(data)
	    end
		socketHelper:attackPosErrorLog(requestCallBack,land)
		return true
	end
end

function G_getAllOpenDialogName()
	local allStr=""
	if base and base.commonDialogOpened_WeakTb then
		for k,v in pairs(base.commonDialogOpened_WeakTb) do
		    local dialog = base.commonDialogOpened_WeakTb[k]
		    if dialog ~= nil then
		        allStr=allStr.."--"..(dialog.dialogName or "nil")
		    end
		end
	end
	return allStr
end

function G_BuglyLog(str)
	if G_curPlatName() == "0" then
		do return end
	end
	-- print("G_log..", str)
	local tmpTb={}
    tmpTb["action"]="buglyLog"
    tmpTb["parms"]={}
    tmpTb["parms"]["str"]=str
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

function G_veriHttpRequest(url, params, callback)--请求验证前的 拉取要验证的图
    require "luascript/script/global/luaBase64"
    local httpURL = url or "http://" .. base.serverIp .. "/tank-server/public/index.php/api/verifica/code"
    local reqTb = params or { uid = playerVoApi:getUid(), zoneid = base.curZoneID }
    local responseStr = G_sendHttpRequestPost(httpURL, "", reqTb)
    if responseStr and responseStr ~= "" then
        local sData = G_Json.decode(responseStr)
        -- print("http response")
        -- G_dayin(sData)
        if callback and sData.ret ~= -201 then
        	callback(sData)
        else
	        if sData and sData.ret == 0 then
	            if sData.data and sData.data.img then
	                local path = CCFileUtils:sharedFileUtils():getWritablePath().."tank"..deviceHelper:getCVersion().."/"
	                local imgData = string.gsub(sData.data.img, '\r\n', '')
	                local deCodeData = ZZBase64:decode(imgData)
	                local imgPath = path .. "veriImg.png"
	                local file,errorInfo = io.open(imgPath, "w")
	                file:write(deCodeData)
	                file:close()
	                
	                local needTb = {"veri", getlocal("veriStr"), imgPath, true}
	                require "luascript/script/game/scene/gamedialog/verifyCodeSmallDialog"
				    local td=verifyCodeSmallDialog:new()
				    td:init(100, sceneGame, needTb)
	            end
	        elseif sData and sData.ret == -201 then
	            G_showCoolingTimeTip(-201, nil, sData)
	            do return end
	        end
	    end
    end
end

function G_showCoolingTimeTip(ctype, layNum, sData)--冷却时间提示
	if sData then 
		if sData.data and sData.data.forbidTs then
        	base.verifyCoolingEndTs = tonumber(sData.data.forbidTs)
        	print("forbidTs === ",base.verifyCoolingEndTs)
	    else
	        base.verifyCoolingEndTs = base.serverTime + 3600
	    end
	end
    local tipStr = ""
    if ctype == -201 then
    	print("base.verifyCoolingEndTs == ",base.verifyCoolingEndTs,base.serverTime < base.verifyCoolingEndTs)
        if base.verifyCoolingEndTs and base.serverTime < base.verifyCoolingEndTs then
            tipStr = getlocal("vrify_frequently", {GetTimeStr(base.verifyCoolingEndTs - base.serverTime)})
        end
    end
    if tipStr ~= "" then
        G_showTipsDialog(tipStr, nil, layNum or 101)
    end
end

-- 登录之后请求游戏需要的数据，数据量大，不可在其他逻辑调用！！！！！
function G_getGameNeedData()

	-- 如果是鸿蒙子平台，改为间隔时间请求
	if G_checkShow3kModeBtn() == true then
		require "luascript/script/global/requestQueueVoApi"
        requestQueueVoApi:init()
		buildingCueMgr:init(nil,true)
		G_getGameNeedData_ohos()
		do return end
	end

	local function allTheQuestEnd()  --最后调用此方法防止撞车
		if allianceVoApi then
			allianceVoApi:setRecommonFlag()
			allianceVoApi:setRecommonTimes()
		end
	end

	local function getAllianceGiftCallBack()
		allTheQuestEnd()
	end

	-- 军团礼包数据
	local function warInfoCallBack()
		if allianceGiftVoApi and  allianceGiftVoApi:checkCanGetData() == true then
			allianceGiftVoApi:initData(0, getAllianceGiftCallBack)
		else
			getAllianceGiftCallBack()
		end
	end

	-- 整合模块数据返回后，请求各个大战的数据
	local function nbDataCallBack()
		G_initAllWarData(warInfoCallBack)
	end

	-- 各个模块初始化数据
	local function noteCallBack()
		buildingCueMgr:init(nbDataCallBack)
	end

	local function getActiveCallBack()
		if newGuidMgr:isNewGuiding()==true then
			require "luascript/script/game/gamemodel/chapterTask/chapterTaskVoApi"
			chapterTaskVoApi:getData()
       	else
       		G_getGMautoNote(noteCallBack)
        end
	end

	-- 请求活动数据
	local function getAllianceCallBack()
        G_getActiveList(getActiveCallBack)
    end

    -- 是否已解锁军团
    if buildingVoApi:checkAllianceUnlock() == true then
    	-- 请求军团数据
    	base.allianceTime=nil
	    G_getAlliance(getAllianceCallBack)
	else
		getAllianceCallBack()
	end
end

-- 鸿蒙进入游戏卡顿时间长，将进入游戏之后的连续请求改成队列，每隔0.5秒请求一次
function G_getGameNeedData_ohos()

	-- 是否已解锁军团
    if buildingVoApi:checkAllianceUnlock() == true then
		local function func(cb)
			-- 请求军团数据
			base.allianceTime=nil
			local function callBack()
				if cb then
					cb()
				end

				if allianceGiftVoApi and allianceGiftVoApi:checkCanGetData() == true then
					local function func1(cb1)
						local function callBack1()
							if allianceVoApi then
								allianceVoApi:setRecommonFlag()
								allianceVoApi:setRecommonTimes()
							end
							if cb1 then
								cb1()
							end
						end
						allianceGiftVoApi:initData(0, callBack1)
					end
					requestQueueVoApi:addRequest("allianceGift",func1)
				end
			end
			G_getAlliance(callBack)
		end
		requestQueueVoApi:addRequest("alliance",func)
	end

	if true then
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			G_getActiveList(callBack)
		end
		requestQueueVoApi:addRequest("active",func)
	end

	if newGuidMgr:isNewGuiding()==true then
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			require "luascript/script/game/gamemodel/chapterTask/chapterTaskVoApi"
			chapterTaskVoApi:getData(callBack)
		end
		requestQueueVoApi:addRequest("chapterTask",func)
	else
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			G_getGMautoNote(callBack)
		end
		requestQueueVoApi:addRequest("GMautoNote",func)
	end

	if true then
		local function func(cb)
			local function requestCallBack(fn, data)
				local ret, sData = base:checkServerData(data)
				if ret == true then
					buildingCueMgr:syncData(sData)
					if cb then
						cb()
					end
				end
			end
			local paramTb = {}
			-- 航海锦标赛需要传参数
			if boatRaceVoApi:isOpen() == true then
				paramTb["boatRace"] = boatRaceVoApi:getBoatRaceRequestParams()
			end
			socketHelper:getAllNeedModuleData(requestCallBack, paramTb)
		end
		requestQueueVoApi:addRequest("nbdata1",func)
	end

	if true then
		local function func(cb)
			local function requestCallBack(fn, data)
				local ret, sData = base:checkServerData(data)
				if ret == true then
					buildingCueMgr:syncData(sData)
					if cb then
						cb()
					end
				end
			end
			socketHelper:getAllNeedModuleData2(requestCallBack, {})
		end
		requestQueueVoApi:addRequest("nbdata2",func)
	end

	if true then
		local function func(cb)
			local function requestCallBack(fn, data)
				local ret, sData = base:checkServerData(data)
				if ret == true then
					buildingCueMgr:syncData(sData)
					if mainUI then
						mainUI:updateGuideGirlFlicker()
					end
					if base.playIntegrateSwitch == 1 then
						eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
					end
					if cb then
						cb()
					end
				end
			end
			socketHelper:getAllNeedModuleData3(requestCallBack, {})
		end
		requestQueueVoApi:addRequest("nbdata3",func)
	end

	-- 海域战争
	if allianceDomainVoApi:checkIsLastDay()==true then
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			allianceDomainVoApi:requestThreeList(callBack)
		end
		requestQueueVoApi:addRequest("allianceDomainWar",func)
	end

	-- 军团跨服战
	if base.serverWarTeamSwitch==1 then
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			serverWarTeamVoApi:getWarInfo(callBack)
		end
		requestQueueVoApi:addRequest("serverWarTeam",func)
	end

	-- 世界争霸
	if base.worldWarSwitch==1 then
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			worldWarVoApi:getWarInfo(callBack)
		end
		requestQueueVoApi:addRequest("worldWar",func)
	end

	-- 平台战
	if platWarVoApi:checkOpen()==true then
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			platWarVoApi:getWarInfo(callBack)
		end
		requestQueueVoApi:addRequest("platWar",func)
	end

	-- 个人跨服战
	if base.personalServerWar==1 then
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			serverWarPersonalVoApi:getWarInfo(callBack)
		end
		requestQueueVoApi:addRequest("serverWarPersonal",func)
	end

	-- 怒海争锋
	if base.serverWarLocalSwitch==1 then
		local function func(cb)
			local function callBack()
				if cb then
					cb()
				end
			end
			serverWarLocalVoApi:getInitData(callBack)
		end
		requestQueueVoApi:addRequest("serverWarLocal",func)
	end
end

-- 同步所有大战的数据队列
function G_initAllWarData(completeCallBack)

	-- 怒海争锋
	local function getServerWarLocalData()
		if base.serverWarLocalSwitch==1 then
			serverWarLocalVoApi:getInitData(completeCallBack)
		else
			completeCallBack()
		end
	end

	-- 个人跨服战
	local function getPersonalServerWarData()
		if base.personalServerWar==1 then
			serverWarPersonalVoApi:getWarInfo(getServerWarLocalData)
		else
			getServerWarLocalData()
		end
	end

	-- 平台战
	local function getPlatWarData()
		if platWarVoApi:checkOpen()==true then
			platWarVoApi:getWarInfo(getPersonalServerWarData)
		else
			getPersonalServerWarData()
		end
	end

	-- 世界争霸
	local function getWorldWarData()
		if base.worldWarSwitch==1 then
			worldWarVoApi:getWarInfo(getPlatWarData)
		else
			getPlatWarData()
		end
	end

	-- 军团跨服战
	local function getServerWarTeamData()
		if base.serverWarTeamSwitch==1 then
			serverWarTeamVoApi:getWarInfo(getWorldWarData)
		else
			getWorldWarData()
		end
	end

	-- 海域战争
	if allianceDomainVoApi:checkIsLastDay()==true then
		allianceDomainVoApi:requestThreeList(getServerWarTeamData)
	else
		getServerWarTeamData()
	end

end

--是否是线上测试服
function G_isTestServer()
	local zid = tonumber(base.curZoneID)
    if zid == 1000 then
        return true
    end
    return false
end

-- 参数table转化为字符串格式
function G_getHttpParamStr(paramTb)
	if paramTb then
		local bRet = nil
		for k, v in pairs(paramTb) do
			bRet = bRet and bRet .. "&" or ""
			bRet = bRet .. k .. "=" .. v
		end
		return bRet
	end
end

-- 是否显示适龄游戏提醒
function G_isShowSchoolAge()
	local platName=math.floor(tonumber(PlatformManage:shared():getPlatformType())/1000)
    if platName==9001 or platName==9002 or platName==9003 then
        return true
    else
        return false
    end
end

-- 3k 获取适龄游戏的年龄
function G_getSchoolAge_3k()
	if G_isShowSchoolAge() == true then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="getSchoolAgeConfig"
        local cjson=G_Json.encode(tmpTb)
        return G_accessCPlusFunction(cjson)
	end
	return ""
end

-- 3k 显示适龄游戏提醒窗口
function G_showSchoolAgeDialog()
	if G_isShowSchoolAge() == true then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="openSchoolAge"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
	end
end

-- 此方法用于适配Jpg背景，该背景精灵y轴锚点必须为1（向上对齐）,通过拉伸将背景向下延长至底部
function G_setIphoneXBgScale(targetSp)
	if G_isIphoneX() then
		if targetSp and targetSp:getContentSize().height < targetSp:getPositionY() then
	        targetSp:setScaleY(targetSp:getPositionY() / targetSp:getContentSize().height)
       	end
    end
end

--新档位获取价格
function G_getMoney_new(idx)
	local midx = idx+200
	local moneyTb= G_getPayCfg("zgMoneyCfg")
	local mType = GetMoneyName()
	return moneyTb[midx][mType]
end
-- 数组倒序
function G_reverseTable(tab)
	local tmp = {}
	for i = 1, #tab do
		local key = #tab
		tmp[i] = table.remove(tab)
	end

	return tmp
end

function G_checkCanShowVideo()
	return false
end

function G_removePlayVideo()
	if G_playVideoLayer then
    	G_playVideoLayer:setPosition(9999,9999)
    	G_playVideoLayer:setVisible(false)
        G_playVideoLayer:removeFromParentAndCleanup(true)
        G_playVideoLayer = nil
    end
end

function G_playVideo(videoPath, callback, parent)
	if G_checkCanShowVideo() == true then
		if G_playVideoLayer == nil then

			local videoLayer = UIVideoPlayer:create()

			local canSkip = false
			local function showSkipHandler()
				if G_isIOS() == false then
					do return end
				end
				if canSkip == nil then
					do return end
				end
				if canSkip == false then
					canSkip = true
					do return end
				end
				if G_playVideoLayer and videoLayer and canSkip == true then
					if videoLayer.addSkipButton then
						videoLayer:addSkipButton()
					end
					canSkip = nil
				end
			end

			G_playVideoLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2,2,2,2), showSkipHandler)
			G_playVideoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
			G_playVideoLayer:setAnchorPoint(ccp(0, 0))
	        G_playVideoLayer:setPosition(0, 0)
	        G_playVideoLayer:setTouchPriority(-999)
	        parent:addChild(G_playVideoLayer)

	        videoLayer:setFileName(videoPath)
	        videoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
	        videoLayer:setKeepAspectRatioEnabled(false)
	        videoLayer:addEventListener(function(sener, eventType)
	            if eventType == kUIVideoPlayer_EventType_PLAYING then --正在播放
	            elseif eventType == kUIVideoPlayer_EventType_PAUSED then --暂停播放
	            elseif eventType == kUIVideoPlayer_EventType_STOPPED then --停止播放
	            elseif eventType == kUIVideoPlayer_EventType_COMPLETED then --播放完成
	            	canSkip = nil
                    if callback then
                    	callback()
                    end
	                G_removePlayVideo()
	            end
	        end)
	        videoLayer:setLandscapeEnabled(false)
	        videoLayer:setVisible(true)
	        videoLayer:setAnchorPoint(ccp(0, 0))
	        videoLayer:setPosition(0, -1)
	        G_playVideoLayer:addChild(videoLayer)

	        videoLayer:play()
	        if G_isIOS() == false and videoLayer.addSkipButton then
	        	videoLayer:addSkipButton()
			end
		end
	else
		if callback then
			callback()
		end
    end
end

function G_getQuickGem(pid, needNum, propItem)
	require "luascript/script/config/gameconfig/gemsDoCfg"
	if needNum<0 then
		return 0
	end
	local function getPid(resName)
        local pid=resName
        if resName == "metal" then 
            pid="r1"
        elseif resName == "oil" then 
            pid="r2"
        elseif resName == "silicon" then 
            pid="r3"
        elseif resName == "uranium" then 
            pid="r4"
        elseif resName=="money" then
            pid="gold"
		elseif resName=="relic" and propItem then
			return resName .. "_" .. propItem.propKey
        end
        return "userinfo_"..pid, "props_"..pid
    end
    local pid1,pid2=getPid(pid)
    local cfg1=gemsDoCfg.propList[pid1]
    local cfg2=gemsDoCfg.propList[pid2]
    local cfg=cfg1 or cfg2
    if cfg==nil then
    	return 0
    end
    local costNum=math.ceil(needNum/cfg.cellNums)*cfg.gems
    return costNum
end

function G_checkTaskGuide(ctb)
	if chapterTaskGuide then
        chapterTaskGuide:checkTaskGuide(ctb)
    end
end

function G_removeTaskGuide()
	if chapterTaskGuide then
        chapterTaskGuide:removeEff()
    end
end


function G_refreshHeroData(reward)
	local oldHeroList=heroVoApi:getHeroList()
	local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(reward,oldHeroList)
	if heroIsExist==true then
		if heroVoApi:heroHonorIsOpen()==true and heroVoApi:getIsHonored(reward.key)==true then
			if addNum and addNum>0 then
				local pid=heroCfg.getSkillItem
				local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
				bagVoApi:addBag(id,addNum)
				
			end
		else
			if newProductOrder then
			else
				local soulId = heroVoApi:getSoulSid(reward.key)
				heroVoApi:addSoul(soulId, addNum)
			end
		end
	elseif heroIsExist==false then
		local vo=heroVo:new()
		vo.hid=reward.key
		vo.level=1
		vo.points=0
		vo.productOrder=tonumber(reward.num)
		vo.skill={}
		local skillTb = heroListCfg[vo.hid].skills
		for i=1,SizeOfTable(skillTb) do
			local sid=skillTb[i][1]
			vo.skill[sid] = 1
		end
		table.insert(oldHeroList,vo)

		heroVoApi:getNewHeroChat(reward.key)
	end
end


function G_isFirtMakeShip()
	if (base.serverTime-playerVoApi:getRegdate()<86400 and base.ft==0) or newGuidMgr:isNewGuiding() == true then
		return true
	else
		return false
	end
end

-- 每次请求回调方法需要刷新界面信息之前，必须调用此方法
function G_checkCanRrefreshAfterRequest(object,ptb)
	if object and object.bgLayer then
		if object.checkCanRefresh and object:checkCanRefresh() == false then
			return false
		end
		if ptb and ptb.layerType and ptb.layerType == "CCLayer" then
			if tolua.isnull(object.bgLayer) == true then
				return false
			end
		else
			if object.dialogLayer and tolua.isnull(object.dialogLayer) == true then
				return false
			end
		end
		
		return true
	else
		return false
	end
end

--对精灵做颜色变化动作
function G_playSpriteTint(sprite, duration, color3b, isAnim, playSelf)
    if playSelf == true and tolua.cast(sprite, "CCSprite") then
        if isAnim == true then
            local tintTo = CCTintTo:create(duration, color3b.r, color3b.g, color3b.b)
            sprite:runAction(tintTo)
        else
            sprite:setColor(ccc3(color3b.r, color3b.g, color3b.b))
        end
    end
    local childArray = sprite:getChildren()
    if childArray and tolua.cast(childArray, "CCArray") then
        local childCount = childArray:count()
        for k = 0, childCount - 1 do
            local obj = tolua.cast(childArray:objectAtIndex(k), "CCSprite")
            if obj then
                G_playSpriteTint(obj, duration, color3b, isAnim, true)
            end
        end
    end
end

-- 根据关卡数返回章节和关卡数
function G_getChapterNum(cNum)
	local chapterNum = checkPointVoApi:getChapterNum()
    local k1=math.ceil(cNum/chapterNum)
    local k2=cNum%chapterNum
    if k2==0 then
        k2=chapterNum
    end
    return {k1,k2}
end

-- 判断是不是 ipad add by wangdongqi [2021/08/30]
function G_isIPad(num1, num2)
    if G_VisibleSize.height==960 and G_VisibleSize.width==640 then
        return num1
    end
    return num2
end

--添加数字图片
function G_getNumberFont(num, pictureName)
    local numNode = CCNode:create()
    local len = string.len(num)
    local total = tonumber(num)
    local tmpSp  = CCSprite:createWithSpriteFrameName(pictureName.."5.png")
    local spWidth = tmpSp:getContentSize().width
    local nodeWidth = spWidth * len
    numNode:setContentSize(CCSizeMake(nodeWidth, tmpSp:getContentSize().height))
    local posTb = G_getIconSequencePosx(2,spWidth,nodeWidth/2,len)
    for i = 1, len do
        local lastNum = math.floor(total / math.pow(10, len - i))
        total = total % math.pow(10, len - i)
        local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
        numspr:setPositionX(posTb[i])
        numNode:addChild(numspr)
    end
    return numNode
end

-- 新的批量购买
function G_showNewPropsBuyWithSliderSD(layerNum,titleStr,buyItem,costTb,callback,maxNum,useNum,btnStr)
	require "luascript/script/game/scene/gamedialog/planeZjgx/planeZjgxBuyPropsWithSliderSD"
	local td = planeZjgxBuyPropsWithSliderSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 590, dataTb={buyItem=buyItem, costTb=costTb, callback=callback, maxNum=maxNum, useNum=useNum, btnStr=btnStr}}
	td:init(params)
end

-- 另外一套资源图标
function G_getResourceIcon1(rkey)
    local picStr
    if rkey == "r1" then
        picStr="newUI_resIcon_metal.png"
    elseif rkey == "r2" then
        picStr="newUI_resIcon_oil.png"
    elseif rkey == "r3" then
        picStr="newUI_resIcon_silicon.png"
    elseif rkey == "r4" then
        picStr="newUI_resIcon_uranium.png"
    end
    return picStr
end

-- 资源名字
function G_getResourceNameByKey(rkey)
    local nameStr
    if rkey == "r1" then
        nameStr=getlocal("metal")
    elseif rkey == "r2" then
        nameStr=getlocal("oil")
    elseif rkey == "r3" then
        nameStr=getlocal("silicon")
    elseif rkey == "r4" then
        nameStr=getlocal("uranium")
    end
    return nameStr
end

function G_checkPropCanUpgrade(cfg)
	if cfg and cfg.tarGetP and cfg.needP then
		return true
	else
		return false
	end
end

function G_showPropUpgradeSmallDialog(layerNumm,parent,pid,callback)
	require "luascript/script/game/scene/gamedialog/propUpgradeSmallDialog"
    local td=propUpgradeSmallDialog:new()

    local params = {}
    params.width = 535
    params.height = 555
    params.layerNum = layerNum
    params.parent = parent
    params.isUseAmi = true
    params.closeUseAmi = true
    params.titleStr = getlocal("propUpgradeTitle")
    params.dataTb = { propKey = pid, useCallBack=callback }

    td:init(params)
end

function G_getMoney_us(index)
	local moneyTb= G_getPayCfg("zgMoneyCfg_us")[G_isIOS() and "ios" or "android"]
	return moneyTb[index]
end

-- 根据档位获取对应的价格用来展示
function G_getMoneyName(index)
	local goldNum = 0
    local moneyNum=0
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    if G_isGermony() then
        moneyNum=G_getMoney_new(index)
        goldNum=0 --德国都是不给钻的
    elseif G_checkPlatIsUs()==true then
    	moneyNum=G_getMoney_us(index).money
    	goldNum=0 --北美都是不给钻的
    else
        if index<7 then
        	local payCfg=G_getPayCfg("platCfgStoreCfg")
            local moneyTb = payCfg.money[GetMoneyName()]
            moneyNum=moneyTb[7-index]
            goldNum = payCfg.gold[7-index]
        else
            local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
            moneyNum=RMBTb[index].rmb
            goldNum = RMBTb[index].gold
        end
    end
    return moneyNum,mType,goldNum
end

-- 根据档位调用充值接口
function G_gotoPay(price,parStr,layerNum)
    if G_isGermony() == true or G_checkPlatIsUs() == true or G_checkPlatIsRussia() == true then
        G_goZeroPay(price,parStr,layerNum)
    else
    	if price<7 then
    		vipVoApi:gotoRecharge(7-price,layerNum,nil,nil,tostring(parStr))
    	else
        	vipVoApi:gotoRecharge_forZeroPay(price, parStr)
        end
    end
end

-- 根据档位获得VIP点，重置不给钻用
function G_getVipPoint(price)
	if G_isGermony() == true then
        return zgmatchCfg.worthGems[price]
    else
    	if price<7 then
    		-- vip点数
	        local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
	        if tmpStoreCfg==nil then
	            tmpStoreCfg=localCfg
	        end
	        return tmpStoreCfg["gold"][7-price]
    	else
        	return zgmatchCfg.worthChina[price]
        end
    end
end

--格式化游戏属性值
--k 属性key，数字key或者字符串key
--v 属性值
--places 保留小数点几位
--isMultiply100 是否乘以100，因为有的功能里他自己已经乘过100了，这时候该参数得传false
--isWithPercentSymbol是否带百分号，因为有些文本里已带了百分号，则返回值无需再带百分号
--击破 防护 带兵量 先手值 反先手值显示为数字，其他属性显示为百分比
function G_keepAttributeValue(k, v, places, isMultiply100, isWithPercentSymbol)
    v = v or 0
    if k == 201 or k == "armor" or k == 202 or k == "arp" or k == 225 or k == "first" or k == 226 or k == "add" or k == 227 or k == "antifirst" then
        return G_keepNumber(v, places)
    else
        local num = 0
        if isMultiply100 == false then
            num = G_keepNumber(v, places)
        else
            num = G_keepNumber(v * 100, places)
        end

        isWithPercentSymbol = (isWithPercentSymbol == nil) and true or isWithPercentSymbol

        if G_isInteger(num) then
            if isWithPercentSymbol then
                return string.format("%d%%", math.floor(num))
            else
                return string.format("%d", math.floor(num))
            end
        else
            if isWithPercentSymbol then
                return string.format("%s%%", num)
            else
                return string.format("%s", num)
            end
        end
    end
end

function G_isInteger(num)
    if math.floor(num) == num then
        return true
    end
    return false
end

function G_createMultiTabbed(tabNameTb, callbackTb, tabPic, tabSelectPic, lspace, fontSize, scTb)
    require "luascript/script/componet/multiTabbed"
    local multiTab = multiTabbed:new()
    multiTab:createTabs(tabNameTb, callbackTb, tabPic, tabSelectPic, lspace, fontSize, scTb)
    return multiTab
end

function G_createTableView(tvSize, cellNum, cellSize, cellCallFunc, isHorizontal, touchBeganFunc, touchMovedFunc)
    local cellCount = cellNum or 0
    if type(cellNum) == "function" then
        cellCount = cellNum()
    end
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            if type(cellNum) == "function" then
                cellCount = cellNum()
            end
            return cellCount
        elseif fn == "tableCellSizeForIndex" then
            return (type(cellSize) == "function") and cellSize(idx, cellCount) or cellSize
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            if type(cellCallFunc) == "function" then
                local cSize = (type(cellSize) == "function") and cellSize(idx, cellCount) or cellSize
                cellCallFunc(cell, cSize, idx, cellCount)
            end
            return cell
        elseif fn == "ccTouchBegan" then
            if touchBeganFunc and type(touchBeganFunc) == "function" then
                touchBeganFunc()
            end
            return true
        elseif fn == "ccTouchMoved" then
            if touchMovedFunc and type(touchMovedFunc) == "function" then
                touchMovedFunc()
            end
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(function(...) return tvCallBack(...) end)
    if isHorizontal == true then
        return LuaCCTableView:createHorizontalWithEventHandler(hd, tvSize, nil)
    else
        return LuaCCTableView:createWithEventHandler(hd, tvSize, nil)
    end
end

function getItemFromServer(id, num)
    local arr = Split(id, "_")
    local rtype = G_rewardType(arr[1])
    local rkey = arr[2]
    if rtype == "ac" and arr[3] then
        rkey = string.format("%s_%s", arr[2], arr[3])
    end
    local name, pic, desc, id, index, eType, equipId, bgname, iconImage, iext = getItem(rkey, rtype, num)
    return {name = name, num = num, pic = pic, iconImage = iconImage, desc = desc, id = id, type = rtype, index = index, key = rkey, eType = eType, equipId = equipId, bgname = bgname, extend = extend, iext = iext}
end

--获取分辨率类型
function G_getIphoneType()
    if((G_VisibleSize.height / G_VisibleSize.width) >= 1250 / 640)then
        return G_iphoneX
    end
    if G_isIphone5() == true then
        return G_iphone5
    end
    return G_iphone4
end


local setmetatableindex_
setmetatableindex_ = function(t, index)
    if type(t) == "userdata" then
        local peer = tolua.getpeer(t)
        if not peer then
            peer = {}
            tolua.setpeer(t, peer)
        end
        setmetatableindex_(peer, index)
    else
        local mt = getmetatable(t)
        if not mt then mt = {} end
        if not mt.__index then
            mt.__index = index
            setmetatable(t, mt)
        elseif mt.__index ~= index then
            setmetatableindex_(mt, index)
        end
    end
end
setmetatableindex = setmetatableindex_

function class(classname, ...)
    local cls = {__cname = classname}

    local supers = {...}
    for _, super in ipairs(supers) do
        local superType = type(super)
        assert(superType == "nil" or superType == "table" or superType == "function",
            string.format("class() - create class \"%s\" with invalid super class type \"%s\"",
                classname, superType))

        if superType == "function" then
            assert(cls.__create == nil,
                string.format("class() - create class \"%s\" with more than one creating function",
                    classname));
            -- if super is function, set it to __create
            cls.__create = super
        elseif superType == "table" then
            if super[".isclass"] then
                -- super is native class
                assert(cls.__create == nil,
                    string.format("class() - create class \"%s\" with more than one creating function or native class",
                        classname));
                cls.__create = function() return super:create() end
            else
                -- super is pure lua class
                cls.__supers = cls.__supers or {}
                cls.__supers[#cls.__supers + 1] = super
                if not cls.super then
                    -- set first super pure lua class as class.super
                    cls.super = super
                end
            end
        else
            error(string.format("class() - create class \"%s\" with invalid super type",
                        classname), 0)
        end
    end

    cls.__index = cls
    if not cls.__supers or #cls.__supers == 1 then
        setmetatable(cls, {__index = cls.super})
    else
        setmetatable(cls, {__index = function(_, key)
            local supers = cls.__supers
            for i = 1, #supers do
                local super = supers[i]
                if super[key] then return super[key] end
            end
        end})
    end

    if not cls.ctor then
        -- add default constructor
        cls.ctor = function() end
    end
    cls.new = function(...)
        local instance
        if cls.__create then
            instance = cls.__create(...)
        else
            instance = {}
        end
        setmetatableindex(instance, cls)
        instance.class = cls
        instance:ctor(...)
        return instance
    end
    cls.create = function(_, ...)
        return cls.new(...)
    end

    return cls
end

function handler(obj, method)
    return function(...)
        return method(obj, ...)
    end
end

function G_requireLua(path)
    return require("luascript/script/"..path)
end

--获取属性值的字符串显示形式
function G_getPropertyValueStr(pkey, pv, isFormat)
    if pkey == "add" or pkey == "first" or pkey == "antifirst" or pkey == "armor" or pkey == "arp" or pkey == "ai_reduce" or pkey == "tc" then
        if isFormat == true then
            return FormatNumber(pv)
        else
            return tostring(pv)
        end
    else
        return (pv * 100) .. "%"
    end
end

-- 获取某种属性数值显示出来需要乘的倍数 1 -- 原始值 100 -- 需要*100的百分比格式
function G_getPropertyMultipleValue(pkey)
	local multNum = 1
    if pkey == "add" or pkey == "troopsAdd" or pkey == "first" or pkey == "antifirst" or pkey == "armor" or pkey == "arp" or pkey == "ai_reduce" or pkey == "tc" or pkey == "mRefresh" then
        multNum = 1
    else
        multNum = 100
    end
	return multNum
end

function G_addRichLabel(parent, posTb, str, ptb)
    ptb = ptb or {}
    local lb, rh = G_getRichTextLabel(str, ptb.color, ptb.ft or 20, ptb.fw, ptb.kAlignment or kCCTextAlignmentLeft, ptb.vAlignment or kCCVerticalTextAlignmentTop, ptb.hSpace)
    lb:setAnchorPoint(ptb.anchorCcp or ccp(0, 1))
    lb:setPosition(posTb or ccp(0, 0))
    if ptb.zorder then
        parent:addChild(lb, ptb.zorder)
    else
        parent:addChild(lb)
    end
    return lb, rh
end

function G_getMoneyName2(index)
    local moneyNum,mType=G_getMoneyName(index)
    return moneyNum..mType
end

-- -- 根据档位调用充值接口
-- function G_gotoPay(price,parStr,layerNum)
--     if G_isGermony() == true then
--         G_goZeroPay(price,parStr,layerNum)
--     else
--         vipVoApi:gotoRecharge_forZeroPay(price, parStr)
--     end
-- end

--给一个精灵添加晃动动画
function G_addShake(target, shakeRange, shakeRate, repeatNum, dt)
    if target == nil then
        do return end
    end
    local time = shakeRate or 0.1
    local range = shakeRange or 20
    local delayTime = dt or 2
    local rotate1 = CCRotateTo:create(time, range)
    local rotate2 = CCRotateTo:create(2 * time, -range)
    local rotate3 = CCRotateTo:create(2 * time, range / 2)
    local rotate4 = CCRotateTo:create(2 * time, -range / 2)
    local rotate5 = CCRotateTo:create(time, 0)
    local delay = CCDelayTime:create(delayTime)
    local acArr = CCArray:create()
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    acArr:addObject(rotate3)
    acArr:addObject(rotate4)
    acArr:addObject(rotate5)
    acArr:addObject(delay)
    local seq = CCSequence:create(acArr)
    if repeatNum and repeatNum > 0 then
        target:runAction(CCRepeat:create(seq, num))
    else
        target:runAction(CCRepeatForever:create(seq))
        
    end
end

-- 获取多少级以上的船
function G_getAllShipByLeveUp(showLevel)
    return tenderVoApi:getCanSelectShips({},nil,showLevel,nil,true)
end

function G_getNPCName(npcId)
    local idx=math.ceil(npcId*0.1)%10
    idx=idx==0 and idx+2 or idx
    local str=getlocal("alienWeapon_npc_name_1_"..idx)

    local idx2=math.max(1,npcId%10)
    local str2=getlocal("alienWeapon_npc_name_2_"..idx2)

    local idx3=math.max(1,(idx+idx2)%10)
    local str3=getlocal("alienWeapon_npc_name_3_"..idx3)

    return str..str2..str3
end

function G_checkNewMainUI()
	if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
		return true
	else
		return false
	end
end

function G_getNewUINumber(old, new)
	return G_checkNewMainUI() == true and new or old
end

function G_getItemIcon2(item, size, isCheckDetail, layerNum, callback, params)
    local ext = params or {}
    local priority = layerNum and (-(layerNum - 1) * 20 - 2) or -1
    if ext.priority then
        priority = ext.priority
    end
    local icon = LuaCCSprite:createWithSpriteFrameName("BlackBg.png", function () end)
    icon:setContentSize(CCSizeMake(size, size))
    icon:setOpacity(0)
    icon:setAnchorPoint(ext.anchorCcp or ccp(0.5, 0.5))

    if (not item.bgname or item.bgname == "") and ext.isFixBg then --如果没有背景图，固定显示一个默认的背景图
        G_addSp(icon, getCenterPoint(icon), "Icon_BG.png", {anchorCcp = Anchor.MiddleCenter, scale = size / 78})
    end

    local isNumShow = (ext.isNumShow == nil) and true or ext.isNumShow
    local numBgShow = (ext.numBgShow == nil) and true or ext.numBgShow
	numBgShow = false
    local sp= G_getItemIcon(item, 100, true, layerNum, function ()
        local show = true
        if callback then 
            show = callback()
            if show == nil then
                show = true
            end
        end
        if isCheckDetail == true and show == true and layerNum then
            return true--G_showNewPropInfo(layerNum + 1, true, true, nil, item, (not isNumShow))
        end
    end, nil, nil, nil, nil, nil, ext.isAddEmblemBg)
	local scale = size / math.max(G_getW(sp), G_getH(sp))
    sp:setScale(size / math.max(G_getW(sp), G_getH(sp)))
    sp:setTouchPriority(priority)
    sp:setPosition(getCenterPoint(icon))
    icon:addChild(sp)
    if ext.opacity then
        sp:setOpacity(ext.opacity)
    end
    if isNumShow == true then
        local fontSize = ext.fontSize or 18
        local num = item.num
        local numFormat = ext.numFormat or false
        if numFormat == true then
            num = FormatNumber(num)
        end
        num = "x"..num
        local numLb = G_addLb(icon, ccp(size - 5, 3), num, (fontSize or 22) / scale, {anchorCcp = ccp(1, 0), childNum = 2, tag = 102})
        if numBgShow == true then
            local bgWidth, bgHeight = 0.6 * G_getW(icon), G_getH(numLb)
            local numBg = G_addSp(icon, ccp(size - 5, 5), "BlackAlphaBg.png", {anchorCcp = ccp(1, 0), tag = 101})
            numBg:setFlipX(true)
            numBg:setScaleX(bgWidth / numBg:getContentSize().width)
            numBg:setScaleY(bgHeight / numBg:getContentSize().height)
            if ext.isFullBg then
                numBg:setScaleX(size / numBg:getContentSize().width)
            end
        end
    end
    return icon
end

function G_removeMagnifier(magnifier)
    if magnifier.circleAnim and magnifier.circleAnim.stop  and type(magnifier.circleAnim.stop) == "function" then
        magnifier.circleAnim:stop()
        magnifier.circleAnim=nil
    end
    local sp = tolua.cast(magnifier:getChildByTag(101), "CCSprite")
    if sp then
        sp:stopAllActions()
        sp:removeFromParentAndCleanup(true)
        sp = nil
    end
end

-- 是否是2022年10月5号以后
function G_is2022_10_05()
	-- {"hour":8,"min":0,"wday":5,"day":1,"month":1,"year":1970,"sec":0,"yday":1,"isdst":false}
	-- local time=os.date("*t",base.serverTime)
	-- local year=tonumber(time.year or 0)
	-- local month=tonumber(time.month or 0)
	-- local day=tonumber(time.day or 0)
	-- if year>=2022 and month>=10 and day>=1 then
		-- return true
	-- end
	-- return false

	return base.isNewPay==1
end

-- G_is2023_02_07
function G_is2023_02_07()
	return base.isNewPay2==1
end

function G_getPayCfg(cfgName)
	local payCfg=nil
	if cfgName=="zgMoneyCfg" then
		require"luascript/script/config/gameconfig/zgMoneyCfg"
		payCfg = (G_is2022_10_05()==true and zgMoneyCfg2 or zgMoneyCfg)
	elseif cfgName=="zgMoneyCfg_us" then
		require"luascript/script/config/gameconfig/zgMoneyCfg"
		payCfg = zgMoneyCfg_us
	elseif cfgName=="thirdPayCfg" then
		require "luascript/script/config/gameconfig/thirdPayCfg"
		payCfg = (G_is2022_10_05()==true and thirdPayCfg2 or thirdPayCfg)
	elseif cfgName=="platCfgStoreCfg" then
		-- payCfg = (G_is2022_10_05()==true and platCfg.platCfgStoreCfg[G_curPlatName().."_new"] or platCfg.platCfgStoreCfg[G_curPlatName()])
		if G_is2022_10_05()==true and (tonumber(G_curPlatName())==9005001 or tonumber(G_curPlatName())==9005002) then
			payCfg = getPayCfg_default()
		else
			payCfg=platCfg.platCfgStoreCfg[G_curPlatName()]
		end
	end

	print("G_is2022_10_05..... ", cfgName, G_is2022_10_05()==true, G_curPlatName())
	-- G_dayin(payCfg)
	return payCfg
end

function getPayCfg_EUR_default()
	return {"129.99","64.99","39.99","19.99","6.99","1.19"}
end
function getPayCfg_EUR_default2()
	if G_is2023_02_07()==true then
		return {"109.99","54.99","32.99","16.99","5.99","0.99"}
	else
		return {"94.99","47.99","28.99","14.99","4.99","0.89"}
	end
end

-- 默认档位 6档
function getPayCfg_default()
	local eurCfg=getPayCfg_EUR_default()
	local money={
        USD_AR={"109.99","54.99","32.99","16.99","5.99","0.99"},
        CHF_CH={"110.00","55.00","32.00","17.00","6.00","1.00"},
        MXN_MX={"2799.00","1399.00","849.00","429.00","149.00","25.00"},
        GBP_GB=getPayCfg_EUR_default2(),
        EUR=eurCfg,
        EUR_DE=eurCfg,
        EUR_ES=eurCfg,
        EUR_IE=eurCfg,
        EUR_LU=eurCfg,
        EUR_NL=eurCfg,
        EUR_AT=eurCfg,
        EUR_CH=eurCfg,
    }
    local payCfg={
        money=money,
        moneyType={EUR="€",EUR_DE="€",EUR_LU="€",EUR_IE="€",EUR_AT="€",EUR_CH="€",EUR_NL="€",GBP_GB="£",CHF_CH="CHF",MXN_MX="$",USD_AR="$",EUR_ES="€"},
        gold={"8800","3570","2030","980","305","50"},
        goldPreferential={"","","","","",""},
    }
    return payCfg
end

function getPayCfg_EUR_third()
	return {"349.99","239.99","129.99","64.99","39.99","19.99","6.99","1.19"}
end

function getPayCfg_EUR_third2()
	if G_is2023_02_07()==true then
		return {"299.99","199.99","109.99","54.99","32.99","16.99","5.99","0.99"}
	else
		return {"249.99","174.99","94.99","47.99","28.99","14.99","4.99","0.89"}
	end
end

-- 第三方充值档位
function getPayCfg_third()
	local eurCfg=getPayCfg_EUR_third()
	local money={
        USD_AR={"299.99","199.99","109.99","54.99","32.99","16.99","5.99","0.99"},
        CHF_CH={"300.00","200.00","110.00","55.00","32.00","17.00","6.00","1.00"},
        MXN_MX={"7999.00","4999.00","2799.00","1399.00","849.00","429.00","149.00","25.00"},
        GBP_GB=getPayCfg_EUR_third2(),
        EUR=eurCfg,
        EUR_DE=eurCfg,
        EUR_ES=eurCfg,
        EUR_IE=eurCfg,
        EUR_LU=eurCfg,
        EUR_NL=eurCfg,
        EUR_AT=eurCfg,
        EUR_CH=eurCfg,
    }
    return money
end

-- 自定义档位欧元价格
function G_getPayCfg_EUR_zgMoney(pid)
	local cfg={
		[201]=1.19,
		[202]=6.99,
		[207]=11.99,
		[203]=19.99,
		[204]=39.99,
		[205]=64.99,
		[206]=129.99,
		[208]=3.49,
		[209]=4.99,
		[210]=5.99,
		[211]=22.99,
		[212]=44.99,
	}
	return cfg[pid]
end

-- 自定义档位欧元价格2
function G_getPayCfg_EUR_zgMoney2(pid)
	local cfg2={
		[201]=0.89,
		[202]=4.99,
		[203]=14.99,
		[204]=28.99,
		[205]=47.99,
		[206]=94.99,
		[207]=8.99,
		[208]=2.49,
		[209]=3.49,
		[210]=4.99,
		[211]=19.99,
		[212]=39.99,
	}
	local cfg={
		[201]=0.99,
		[202]=5.99,
		[203]=16.99,
		[204]=32.99,
		[205]=54.99,
		[206]=109.99,
		[207]=9.99,
		[208]=2.99,
		[209]=3.99,
		[210]=4.99,
		[211]=19.99,
		[212]=39.99,
	}
	if G_is2023_02_07()==true then
		return cfg[pid]
	else
		return cfg2[pid]
	end
end

-- 通用的直购测试接口（只适用于在本地测试直购）
function G_testPay(parStr, callFunc)
	local function callBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callFunc then
				callFunc()
			end
			G_closeAllCommonDialog()
		end
	end
	socketHelper:jzpy_testPay(parStr,callBack)
end

--3k 联运 是否显示隐私政策（老版，待废弃）
function G_isShowPrivacyBtn()
	if (G_curPlatName()=="9002002" and G_Version>53) or G_curPlatName()=="0" then
        return true
    else
    	deviceHelper:luaPrint("G_isShowPrivacyBtn...")
	    local tmpTb={}
	    tmpTb["action"]="customAction"
	    tmpTb["parms"]={}
	    tmpTb["parms"]["type"]="checkShowPrivacy"
	    local cjson=G_Json.encode(tmpTb)
	    return G_accessCPlusFunction(cjson)=="1"
    end
end

--3k 联运 显示隐私政策界面（老版，待废弃）
function G_openPrivacyView()
	deviceHelper:luaPrint("G_openPrivacyView...")
    local tmpTb={}
    tmpTb["action"]="customAction"
    tmpTb["parms"]={}
    tmpTb["parms"]["type"]="openPrivacy"
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end


--3k 联运 是否显示隐私政策
function G_checkShowKKKPersonBtn()
	if G_curPlatName()=="0" then
        return true
    else
    	deviceHelper:luaPrint("G_kkkPrivacyHandler...")
	    local tmpTb={}
	    tmpTb["action"]="customAction"
	    tmpTb["parms"]={}
	    tmpTb["parms"]["type"]="checkShowKKKPerson"
	    local cjson=G_Json.encode(tmpTb)
	    return G_accessCPlusFunction(cjson)=="1"
    end
end

--3k 联运 显示隐私政策界面
function G_kkkPrivacyHandler(key)
	deviceHelper:luaPrint("G_kkkPrivacyHandler..."..key)
    local tmpTb={}
    tmpTb["action"]="customAction"
    tmpTb["parms"]={}
    tmpTb["parms"]["type"]=key
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

-- 判断目标是否为野指针 
-- target类型包括：CCNode,CCLayer,CCSprite,CCMenu等所有原生类。我们自己封装的LuaCCSprite,LuaCCScale9Sprite,LuaCCTableView不支持。
function G_isNull(target)
	return tolua.isnull(target)
end

function G_setForbidFlag()
	-- 只有国内ios生效
	if G_curPlatName()=="9002001" or G_curPlatName()=="9002002"  or G_curPlatName()=="9002004" then
		G_loginSceneNeedForbid = SocketHandler:getCurSecondTime()
	end
end
function G_checkPlusNum(value)
	if value<0 then
		return value
	else
		return "+"..value
	end
end
function G_clearForbidFlag()
	G_loginSceneNeedForbid = nil
end

function G_getForbidFlag()
	return G_loginSceneNeedForbid
end

function G_checkCanLogin(noTips)
	if G_getForbidFlag() == nil then
		return true
	else
		if SocketHandler == nil then
			return true
		end
		local cur = SocketHandler:getCurSecondTime()
		if cur - G_getForbidFlag() > 5 then
			return true
		else
			if noTips ~= true then
				G_showTipsDialog(getlocal("loginSceneWaitTime"))
			end
			return false
		end
	end
end

-- 是否为北美绿洲平台
function G_checkPlatIsUs()
	local platHead = string.sub(G_curPlatName(), 1, 4)
	if platHead and platHead == "9012" then
		return true
	else
		return false
	end
end

-- 是否为北美绿洲平台
function G_checkPlatIsRussia()
	local platHead = string.sub(G_curPlatName(), 1, 4)
	if platHead and platHead == "9016" then
		return true
	else
		return false
	end
end

-- 北美是否显示绑定账号界面
function G_checkShowRebind()
	local batchBindKg = base.newBindSwitch or 0
	if G_checkPlatIsUs() == true and batchBindKg > 0 then
		return true
	end
	return false
end

-- 是否已经绑定了
function G_checkHasRebind()
	return playerVoApi:checkUsAccountIsRebind()
end

-- 检测是否进入游戏自动弹出绑定账号界面（一天最多5次）
function G_checkAutoPromptTimes()
	local key = "rebindRGame_"..G_getWeeTs(base.serverTime)
	local num = G_getCache(key)
	if num then
		num = tonumber(num) or 0
		if num < playerCfg.rebindReward.remindtimes then
			return true
		end
	end
	return false
end

-- 北美 弹出绑定账号界面
function G_showRebindAccountSD(layerNum,noCache)

	if noCache ~= true then
		local key = "rebindRGame_"..G_getWeeTs(base.serverTime)
		local num = tonumber(G_getCache(key)) or 0
		G_setCache(key, num + 1)
	end

	require "luascript/script/game/scene/gamedialog/settingsDialog/batchBindAccountDialog"
    local td = batchBindAccountDialog:new()
	local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("rebindAccountTitle"),true,layerNum);
	sceneGame:addChild(vd,layerNum)
	
	-- require "luascript/script/game/scene/gamedialog/settingsDialog/newBindAccountSD"
    -- local td = newBindAccountSD:new()
    -- local params = {width = 530, height = 730, layerNum = layerNum, titleStr = getlocal("rebindAccountTitle")}
    -- td:init(params)
    -- return td
end

G_tmpRebindUserName, G_tmpRebindPassWord = nil, nil
G_isDeleteAccount = nil
function G_rebindCallBackSucess()
	G_cancleLoginLoading()
	if G_isDeleteAccount == true then
		G_isDeleteAccount = nil
		local function confirmHandler()
			G_setTankIsguest("1")
	        base:changeServer()
		end
		smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"),getlocal("platDeleteAccountPrompt1"),false,5,nil,confirmHandler)
		do return end
	end
	playerVoApi:setRebindStatus("bind")
    local function rewardCallBack()
		local batchBindKg = base.newBindSwitch or 1   --开关
		local rewardArr = {
			playerCfg.rebindReward.backReward,
			playerCfg.rebindReward.backReward2,
			playerCfg.rebindReward.backReward3,
		}
        FormatItem2(rewardArr[batchBindKg], true, true, nil, sceneGame, nil, nil, true)
    end
    if G_tmpRebindUserName and G_tmpRebindPassWord then
    	G_saveHistoryAccount({G_tmpRebindUserName, G_tmpRebindPassWord, base.serverTime})
	    G_tmpRebindUserName = nil
	    G_tmpRebindPassWord = nil
	end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if rewardCallBack then
                rewardCallBack()
            end
        end
    end
    socketHelper:rebindGetReward(requestCallBack)
end

function G_rebindCallBackFail()
	G_cancleLoginLoading()
	if G_isDeleteAccount == true then
        G_showSureSD(getlocal("platDeleteAccountPrompt2"), 5)
        G_isDeleteAccount = nil
		do return end
	end
	playerVoApi:setRebindStatus("unbind")
	G_showSureSD(getlocal("rebindAccountPrompt7"), 4)
end

function G_rebindForSdk(params)
	print("customAction：",params.type,params.typeValue)
	if params.value then
		print("customAction：username = ",params.value.username,params.value.password)
	end
    local tmpTb={}
    tmpTb["action"]="customAction"
    tmpTb["parms"]={}
    tmpTb["parms"]["type"]=params.type
    tmpTb["parms"]["value"]=params.value
    tmpTb["parms"]["typeValue"]=params.typeValue
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

-- tag: 1=facebook绑定 2=google绑定 3=苹果绑定 4=切换facebook登录 5=切换google登录 6=切换苹果登录 7=rgame绑定 8=rgame登录
function G_rGameRebind(tag,username,password)
	local params = {}
    if tag == 7 or tag == 8 then
        params.type = "rgameLogin"
        local value = { username=username, password=password, type= tag == 7 and "register" or "login"}
        params.value = value
    else
        local typeTb = {"bindSocialAccount", "switchSocialAccount"}
        local typeValueTb = {"facebook", "googlegame", "apple"}
        params.type = (tag >= 1 and tag <= 3) and typeTb[1] or typeTb[2]
        local idx = tag
        if (tag > 3) then
        	idx = tag - 3
        end
        params.typeValue = typeValueTb[idx]
    end
    G_rebindForSdk(params)
end

function G_checkRgameSdkSwitch(callBack)
	local httpUrl="http://bigship-na-in.raygame1.com/gucenter/rjoylogin.php"
    local reqTb = {plat="us"}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        print("retStr===",retStr)
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.switch == 1)
            end
        end
    end
end

function G_checkStrValid(str)
    local k = 1
    local len = string.len(str)
    while(true) do
        if k > len then
            return true
        end
        local c = string.byte(str,k)
        if not c then
            return false
        end
        if (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or (c >= 48 and c <= 57) then
        else
            return false
        end
        k = k + 1
    end
end

function G_checkRgameAccountValid(layerNum, showTips, username, password, passwordAgain)
	if string.len(username) < 6 then
		if showTips == true then
	        G_showTipsDialog(getlocal("rebindAccountPrompt4"), 28, layerNum+1)
	    end
        do return false end
    end

    if string.len(password) < 6 then
    	if showTips == true then
	        G_showTipsDialog(getlocal("rebindAccountPrompt5"), 28, layerNum+1)
		end
        do return false end
    end

    if G_checkStrValid(username) ~= true then
    	if showTips == true then
	        G_showTipsDialog(getlocal("rebindAccountPrompt1"), 28, layerNum+1)
	    end
        do return false end
    end

    if G_checkStrValid(password) ~= true then
    	if showTips == true then
	        G_showTipsDialog(getlocal("rebindAccountPrompt2"), 28, layerNum+1)
	    end
        do return false end
    end

    if passwordAgain and G_checkIsSameString(password, passwordAgain) == false then
    	if showTips == true then
	        G_showTipsDialog(getlocal("rebindAccountPrompt3"), 28, layerNum+1)
	    end
        do return false end
    end

    return true
end

function G_getHistoryAccount()
    local accountListJsonStr = CCUserDefault:sharedUserDefault():getStringForKey("rayjoyHistoryAccountList")
    local accountList
    if accountListJsonStr and accountListJsonStr ~= "" then
        accountList = G_Json.decode(accountListJsonStr)
        if type(accountList) == "table" then
            table.sort(accountList, function(a, b) return tonumber(a[3]) > tonumber(b[3]) end)
        end
    end
    return accountList
end

function G_saveHistoryAccount(accountDataTb, isResetSave)
    if type(accountDataTb) ~= "table" then
        do return end
    end
    local accountList
    if isResetSave == true then
        accountList = accountDataTb
    else
        local MAX_HISTORY_ACCOUNT_COUNT = 10 --最大历史账号个数
        accountList = G_getHistoryAccount()
        if accountList then
            table.sort(accountList, function(a, b) return tonumber(a[3]) > tonumber(b[3]) end)
            local isExist = false
            for k, v in pairs(accountList) do
                if k > MAX_HISTORY_ACCOUNT_COUNT then
                    break
                end
                if v[1] == accountDataTb[1] then
                    accountList[k][2] = accountDataTb[2]
                    accountList[k][3] = accountDataTb[3]
                    isExist = true
                    break
                end
            end
            if isExist == false then
                table.insert(accountList, 1, accountDataTb)
                local accountListSize = SizeOfTable(accountList)
                if accountListSize > MAX_HISTORY_ACCOUNT_COUNT then
                    for i = 1, accountListSize - MAX_HISTORY_ACCOUNT_COUNT do
                        table.remove(accountList, SizeOfTable(accountList))
                    end
                end
            end
        else
            accountList = {accountDataTb}
        end
    end
    CCUserDefault:sharedUserDefault():setStringForKey("rayjoyHistoryAccountList", G_Json.encode(accountList))
end

G_rGameTmpPid, G_rGameTmpPwd = "", ""

-- rGame登陆 本地存储本次的登录账号和密码
function G_rGameLocalAccountSet(username,password)
	CCUserDefault:sharedUserDefault():setStringForKey("rGameAccountUname",username)
	CCUserDefault:sharedUserDefault():setStringForKey("rGameAccountPwd",password)
	CCUserDefault:sharedUserDefault():flush()
end

-- rGame登陆 获取本地存储的最近一次登录账号和密码
function G_rGameLocalAccountGet()
	local username = CCUserDefault:sharedUserDefault():getStringForKey("rGameAccountUname")
	local password = CCUserDefault:sharedUserDefault():getStringForKey("rGameAccountPwd")
	return username, password
end

function G_rGameDeleteAccount()
    local tmpTb={}
    tmpTb["action"]="customAction"
    tmpTb["parms"]={}
    tmpTb["parms"]["type"]="deleteUser"
    tmpTb["parms"]["userId"]=base.platformUserId
    print("\n rGame deleteAccount platId == ",base.platformUserId)
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

function G_deleteAccountHandler()
	local function confirm()
		G_showLoginLoading(15,true)
		G_isDeleteAccount = true
		G_rGameDeleteAccount()
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png","platDeleteAccount",CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("platDeleteAccountPrompt"),nil,99)
end

-- 获取机器人名字
function G_getRobotName(num1,num2,num3)
	local male1={"阿波","阿道","阿尔","阿姆","阿诺","阿奇","埃达","埃德","埃迪","埃尔","埃里","埃玛","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾尔","艾富","艾理","艾伦","艾略","艾谱","艾萨","艾塞","艾丝","艾文","艾西","爱得","爱德","爱迪","爱尔","爱格","爱莉","爱罗","爱曼","安得","安德","安迪","安东","安格","安纳","安其","安斯","奥布","奥德","奥尔","奥古","奥劳","奥利","奥斯","奥特","巴德","巴顿","巴尔","巴克","巴里","巴伦","巴罗","巴奈","巴萨","巴特","巴泽","柏得","柏德","柏格","柏塔","柏特","柏宜","拜尔","拜伦","班克","班奈","班尼","宝儿","保罗","鲍比","鲍伯","贝尔","贝克","贝齐","本恩","本杰","本森","比尔","比利","比其","彼得","毕维","毕夏","宾尔","波顿","波特","波文","伯顿","伯恩","伯里","伯尼"}
    local male2={"伯特","博格","布德","布拉","布莱","布赖","布兰","布朗","布雷","布里","布鲁","布伦","布尼","布兹","采尼","查德","查尔","达尔","达伦","达尼","大卫","戴夫","戴纳","丹尼","丹普","道格","得利","德博","德尔","德里","德维","德文","邓肯","狄克","迪得","迪恩","迪克","迪伦","迪姆","迪斯","蒂安","蒂莫","杜克","杜鲁","多夫","多洛","多明","尔德","尔特","范尼","菲比","菲蕾","菲力","菲利","菲兹","斐迪","费恩","费力","费奇","费兹","费滋","佛里","夫兰","弗德","弗恩","弗兰","弗朗","弗莉","弗罗","弗农","弗瑞","福特","富宾","富兰","盖尔","盖克","高达","高德","戈登","格吉","格拉","格里","格林","格罗","格纳","葛里","葛列","葛瑞","古斯","哈帝","哈乐","哈里","哈利","哈伦","哈瑞","哈威","海顿","海勒","海洛","海曼"}
    local male3={"韩弗","汉克","汉米","汉姆","汉特","赫伯","赫达","赫尔","赫瑟","亨利","华纳","霍伯","霍尔","霍根","霍华","基诺","吉伯","吉蒂","吉恩","吉罗","吉米","吉姆","吉榭","加百","加比","加尔","加菲","加里","加文","迦勒","迦利","嘉比","贾艾","贾斯","杰弗","杰克","杰奎","杰拉","杰罗","杰农","杰瑞","杰西","杰伊","捷勒","卡尔","卡萝","卡洛","卡玛","卡梅","卡斯","卡特","凯尔","凯里","凯理","凯伦","凯撒","凯斯","凯文","凯希","凯伊","康拉","康那","康奈","康斯","考伯","考尔","柯帝","柯利","科迪","科尔","科林","科兹","克拉","克莱","克劳","克雷","克里","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇里","昆廷","拉丁","拉罕","拉里","拉斯","莱德","莱姆","莱斯","赖安","兰德","兰迪","兰斯","兰特","劳伦","劳瑞"}
    
    if platCfg.platCfgDefaultLocal[G_curPlatName()]=="tw"  or (G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004") then
          male1={"阿波","阿道","阿爾","阿姆","阿諾","阿奇","埃達","埃德","埃迪","埃爾","埃裏","埃瑪","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾爾","艾富","艾理","艾倫","艾略","艾譜","艾薩","艾塞","艾絲","艾文","艾西","愛得","愛德","愛迪","愛爾","愛格","愛莉","愛羅","愛曼","安得","安德","安迪","安東","安格","安納","安其","安斯","奧布","奧德","奧爾","奧古","奧勞","奧利","奧斯","奧特","巴德","巴頓","巴爾","巴克","巴裏","巴倫","巴羅","巴奈","巴薩","巴特","巴澤","柏得","柏德","柏格","柏塔","柏特","柏宜","拜爾","拜倫","班克","班奈","班尼","寶兒","保羅","鮑比","鮑伯","貝爾","貝克","貝齊","本恩","本傑","本森","比爾","比利","比其","彼得","畢維","畢夏","賓爾","波頓","波特","波文","伯頓","伯恩","伯裏","伯尼"}
          male2={"伯特","博格","布德","布拉","布萊","布賴","布蘭","布朗","布雷","布裏","布魯","布倫","布尼","布茲","采尼","查德","查爾","達爾","達倫","達尼","大衛","戴夫","戴納","丹尼","丹普","道格","得利","德博","德爾","德裏","德維","德文","鄧肯","狄克","迪得","迪恩","迪克","迪倫","迪姆","迪斯","蒂安","蒂莫","杜克","杜魯","多夫","多洛","多明","爾德","爾特","範尼","菲比","菲蕾","菲力","菲利","菲茲","斐迪","費恩","費力","費奇","費茲","費滋","佛裏","夫蘭","弗德","弗恩","弗蘭","弗朗","弗莉","弗羅","弗農","弗瑞","福特","富賓","富蘭","蓋爾","蓋克","高達","高德","戈登","格吉","格拉","格裏","格林","格羅","格納","葛裏","葛列","葛瑞","古斯","哈帝","哈樂","哈裏","哈利","哈倫","哈瑞","哈威","海頓","海勒","海洛","海曼"}
          male3={"韓弗","漢克","漢米","漢姆","漢特","赫伯","赫達","赫爾","赫瑟","亨利","華納","霍伯","霍爾","霍根","霍華","基諾","吉伯","吉蒂","吉恩","吉羅","吉米","吉姆","吉榭","加百","加比","加爾","加菲","加裏","加文","迦勒","迦利","嘉比","賈艾","賈斯","傑弗","傑克","傑奎","傑拉","傑羅","傑農","傑瑞","傑西","傑伊","捷勒","卡爾","卡蘿","卡洛","卡瑪","卡梅","卡斯","卡特","凱爾","凱裏","凱理","凱倫","凱撒","凱斯","凱文","凱希","凱伊","康拉","康那","康奈","康斯","考伯","考爾","柯帝","柯利","科迪","科爾","科林","科茲","克拉","克萊","克勞","克雷","克裏","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇裏","昆廷","拉丁","拉罕","拉裏","拉斯","萊德","萊姆","萊斯","賴安","蘭德","蘭迪","蘭斯","蘭特","勞倫","勞瑞"}
    elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="ko" then
        male1={"알프", "알렉", "앤드", "비네", "클라", "데이", "더글", "페르", "프랜", "프레", "가브", "지오", "길버", "그레", "헤롤", "해레", "험프", "레오", "레위", "마이", "니콜", "파트", "패트", "리차", "로버", "사무", "세바", "데오", "빈센", "비비", "월레", "월리", "아그", "안겔", "비트", "엘리", "플로", "게르", "아이", "파트", "로즈", "사비", "실베", "워니", "크로", "레아", "하데", "데메", "헤르 ", "헤스 ", "헤파", "아프", "아르", "네메", "디오", "페르", "헬리", "사투", "키벨", "유피", "넵투", "불카", "포에", "포르 ", "미네", "프시", "아우", "포세", "하 ", "데메 ", "헤 ", "헤스", "헤 ", "아폴", "아프", "아르", "네메", "디", "에", "페르", "프수", "이오스", "헬리", "셀", "레토", "사투", "키", "레이", "프", "스워", "스더", "랜", "리네", "파트", "렌스", "트루", "게르", "실", "워니", "험"}

        male2={"레", "프시", "케", "불", "누스", "워", "먼", "디", "넵투", "플루", "케", "메르", "베스", "누스", "타", "레스", "톤", "나", "카", "워드", "오스", "리시", "포에", "베누", "디아", "마르", "부스", "스", "나", "나", "시", "스", "스", "에일", "라이", "헤 ", "알리", "트", "린", "리", "아", "라", "소피", "프레", "투나", "아", "르바", "세르", "로라", "토스", "이", "로", "포르", "바", "쿠", "미네", "프로", "아우", "피드", "코스", "소스", "세포", "스", "베", "디", "마르스", "쿠리", "누스", "아나", "테", "르", "스토", "파이", "스티", "로", "테", "시", "오니", "유노", "세", "우스", "유", "테르", "레", "아", "르", "벨", "네스", "레", "바", "리루", "리시", "이", "트", "롤", "오", "디", "스타", "프레", "리"}

        male3={"드", "산더", "류", "딕트", "우드", "비드", "라스", "난드", "스", "드릭", "리엘", "프리", "트", "고리", "드", "이스", "리", "르드", "스", "클", "라스", "아", "릭", "드", "트", "엘", "스찬", "도로", "트", "안", "이스", "암", "니스", "라", "스", "자베스", "렌스", "루드", "리네", "시아", "마리", "나", "스타", "드", "노스", "테나", "스 ", "테르 ", "메스", "티아", "스 ", "디테 ", "미스 ", "시스 ", "니 ", "네 ", "오스 ", "누스 ", "레", "테르 ", "누스", "누스 ", "부스 ", "투나", "르바", "케", "로라 ", "이", "데스", "르", "메스", "티아", "스", "론", "디테", "미스", "스", "소스", "로스", "포네", "케", "피", "오스", "네", "레스", "누스", "레", "디", "오", "레고", "베스", "프리", "르드", "리", "레이", "시아", "라", "베", "드", "르"}
	elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="en" and (G_curPlatName()=="0" or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009") then
		male1={"Eden", "Uday", "Zohn", "Iris", "Leon", "Karl", "John", "Quin", "Iwan", "Zona", "Noam", "Mann", "Read", "Oria", "Juli", "Yoko", "Jose", "Zary", "Dale", "Egan", "Milo", "Gant", "Azam", "Leal", "Ewen", "Nyah", "Good", "May", "Orma", "Vico", "Dyer", "Orli", "Lee", "Kent", "Carl", "Nura", "Kyla", "Quy", "Fish", "Ivah", "Rolf", "Gale", "Rick", "Otto", "Yori", "Lyne", "Rich", "Gill", "Zaza", "Ozan", "Zack", "Vivi", "Zina", "Wall", "Berg", "Ward", "Zeus", "Goss", "Gray", "Hays", "Lake", "Fyfe", "Ora", "West", "Dye", "Evy", "Xion", "Cary", "Zion", "Yaro", "Otha", "Nix", "Vann", "Dodd", "Man", "Lea", "Iwi", "Jung", "Hart", "Dell", "Park", "Beal", "Tyus", "Amy", "Abel", "Urit", "Ugra", "Dias", "Lacy", "Cox", "Vin", "Zena", "Uma", "Yaw", "Uri", "King", "Opal", "Tuva", "Rene", "Fred", "Lara", "Rock", "Dent", "Tye", "Koch", "Kane", "Leo", "Yogi", "Eve", "Gary", "Urmi", "Orea", "Tyra", "Burr", "Fox", "Kym", "Zola", "Irma", "Vega", "Max", "Zahi", "Ive", "Fay", "Yvan", "Abe", "Volo", "Dahl", "Mark", "Izzy", "Bean", "Ewan", "Vic", "Ryon", "York", "Oron", "Ione", "Ivar", "Fynn", "Aman", "Ivo", "Oran", "Wood", "Vien", "Witt", "Linn", "Wade", "July", "Edie", "Bess", "Wise", "Tyre", "Zela", "Zak", "Paz", "Jyri", "Kirk", "Evin", "Oz", "Nora", "Dan", "Yaco", "Isai", "Fink", "Bade", "Frye", "Ion", "Kwau", "Link", "Head", "Ivey", "Iser", "Fair", "Kura", "Watt", "Ira", "Lang", "Orso", "Keen", "Viv", "Uwe", "Matt", "Ziba", "Kay", "Jack", "Ray", "Noma", "Pete", "Jean", "Ulla", "Hunt", "Kuba", "Volf", "Orla", "Rhea", "Joe", "Buzz"}

		male2={"Ynez", "Usha", "Ladd", "Hurd", "Azia", "Aza", "Lamb", "Uta", "Isis", "Kya", "Dyna", "Oren", "Noll", "Baez", "Snow", "Dutt", "Lew", "Joan", "Judd", "Bob", "Ruth", "Saul", "Hood", "Ted", "Guy", "Bart", "Mill", "Anne", "Luke", "Joel", "Sam", "Bill", "Peg", "Hutt", "Kit", "Anna", "Lyly", "Mond", "Ella", "Davy", "Evan", "Maud", "Hope", "Jane", "Tout", "Lucy", "Buck", "Vogt", "Eva", "Roy", "Dora", "Bell", "Mike", "Lena", "Toby", "Tony", "Grey", "Rhys", "Hal", "Job", "Hugh", "Wat", "Emma", "Moll", "Lynd", "More", "Lily", "Meg", "Camp", "Josh", "Bray", "Wild", "Aly", "Ben", "Fast", "Hume", "Rusk", "Holt", "Bert", "Gus", "Beck", "Whit", "Rob", "Ann", "Zia", "Burt", "Isar", "Ulan", "Bale", "Ball", "Yale", "Noa", "Pace", "Zula", "Oro", "Orlo", "Nor", "Kern", "Noe", "Kusa", "Van", "Zach", "Epps", "Gyue", "Ugo", "Bush", "Zoie", "Nomi", "Evie", "Puro", "Nyle", "Yong", "Orin", "Dean", "Yara", "Fern", "Yuri", "Roe", "Vira", "Coy", "Zita", "Uru", "Jay", "Vina", "Udo", "Lind", "Xena", "Ives", "Funk", "Finn", "Vigo", "Nola", "Cain", "Fuji", "Penn", "Ever", "Byrd", "Orel", "Wolf", "Redd", "Hawk", "Mack", "Rex", "Zeke", "Zeb", "Udit", "Able", "Katz", "Tate", "Ivy", "Conn", "Ryne", "Ezra", "Peck", "Uva", "Nya", "Zero", "Nyx", "Rice", "Hall", "Gold", "Pack", "Laws", "Zada", "Iver", "Udi", "Farr", "Una", "Land", "Kyle", "Jim", "Mayo", "Ture", "Polk", "Day", "Yael", "Jone", "Yuki", "Isa", "Ute", "Gee", "Zaki", "Ezio", "Neal", "Poe", "Yuna", "Khan", "Quim", "Yena", "Norm", "Rae", "Ware", "Winn", "Ayn", "Frey", "Neil"}


		male3={"Pugh", "Owen", "Key", "Irie", "Kuno", "Best", "Nunn", "Uria", "Vida", "Kush", "Ula", "Bury", "Lynn", "Root", "Umar", "Adam", "Yann", "Pool", "Azin", "Tom", "Aziz", "Ipo", "Kurt", "Dunn", "Burn", "Page", "Hill", "Zade", "Back", "Oved", "Mary", "Ewe", "Irit", "Zora", "Dee", "Vlad", "Howe", "Ewa", "Webb", "Kumi", "Hull", "Gage", "Ling", "Ushi", "Knox", "Turi", "Vine", "Orr", "Nona", "Nori", "Urja", "Utt", "Otis", "Nick", "Law", "Mays", "Zoe", "Earl", "Eyad", "Pike", "Maye", "Vila", "Vera", "Zeki", "Otho", "Isi", "Kerr", "Gore", "Eyal", "Will", "Sims", "Juno", "Reed", "Lysa", "Marx", "Goff", "Tam", "Oral", "Hale", "Lay", "Addy", "Zoan", "Jay", "Azad", "Ayub", "Todd", "Ori", "Juta", "Troy", "Carr", "Ufer", "Rey", "Dick", "Kemp", "Reid", "Zeno", "Long", "Glen", "Zana", "Zoey", "Orly", "Ford", "Deal", "Dana", "Urie", "Gil", "Parr", "Nuri", "Nash", "Ursa", "Lyon", "Azar", "Odom", "Zale", "Gay", "Rosa", "Uba", "Iona", "Zain", "Cash", "Fuad", "Ivan", "Duff", "Zala", "Twin", "Dane", "Bain", "Kidd", "Alva", "Zax", "Noel", "Zoya", "Rose", "Umi", "Nell", "Noah", "Drew", "Fulk", "Baer", "Eddy", "Hess", "Zaid", "Even", "Macy", "Nova", "Zac", "Kaye", "Iola", "Cyle", "Voss", "Zev", "Ring", "Vito", "Hurt", "Yana", "Kuhn", "Daly", "Hahn", "Lane", "Yule", "Irin", "Rea", "June", "Tyla", "Ull", "Pope", "Kyra", "Iram", "Yami", "Levi", "Qara", "Keys", "Orsa", "Nur", "Zea", "Mead", "Ivor", "Hare", "Hay", "Babb", "Jo", "Pate", "Bach", "Noor", "Burl", "Unna", "Levy", "Vick", "Ozzy", "Weir", "Umay", "Case", "Noga", "Isha", "Paul", "Shaw"}
    end

	if num1 > #male1 then
		num1 = num1 % #male1 + 1
	end
	if num2 > #male2 then
		num2 = num2 % #male2 + 1
	end
	if num3 > #male3 then
		num3 = num3 % #male3 + 1
	end
	local name = male1[num1]..male2[num2]..male3[num3]

	return name
end

-- 过滤特殊字符(只允许中文，英文，数字，海外平台不能使用)
function G_filterStrSpecial(s)
	local ss = {}
	local k = 1
	while true do
		if k > #s then break end
		local c = string.byte(s, k)
		if not c then break end
		if c < 192 then
			if (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) then
				table.insert(ss,string.char(c))
			end
			k = k + 1
		elseif c < 224 then
			k = k + 2 
		elseif c < 240 then
			if (c >= 228 and c <= 233) then
				local c1 = string.byte(s, k + 1)
				local c2 = string.byte(s, k + 2)
				if c1 and c2 then
					local a1, a2, a3, a4 = 128, 191, 128, 191
					if c == 228 then a1 = 184
					elseif c == 223 then a2, a4 = 190, c1 ~= 190 and 192 or 165
					end
					if c1 >= a1 and c1 <= a2 and c2 >= a3 and c2 <= a4 then
						table.insert(ss, string.char(c,c1,c2))
					end
				end
			end
			k = k + 3
		elseif c < 248 then
			k = k + 4
		elseif c < 252 then
			k = k + 5
		elseif c < 254 then
			k = k + 6
		end
	end
	return table.concat(ss)
end

-- 检查昵称是否包含特殊字符
function G_checkStrHasSpecial(s)
	local oldLen = string.len(s)
	local newStr = G_filterStrSpecial(s)
	local newLen = string.len(newStr)
	-- 过滤之后，长度有变化，说明包含特殊字符
	if oldLen ~= newLen then
		return true
	end
	return false
end


---------------------------------------------------------移植开箱子新增方法---------------------------------------------------------
G_CrazyBattleGreenFontSrc = "public/crazytank/crazybattle_green_number.fnt"
G_CrazyBattleRedFontSrc = "public/crazytank/crazybattle_red_number.fnt"
G_CrazytankPowerFontSrc = "public/crazytank/crazytank_power_number.fnt"

G_iphoneType_X = false
G_iphoneType_5 = false
G_iphoneType_4 = false

if G_getIphoneType() == G_iphoneX then
    G_iphoneType_X = true
elseif G_getIphoneType() == G_iphone5 then
    G_iphoneType_5 = true
else
    G_iphoneType_4 = true
end

--lua访问继承于c++类对象的方法
function G_getSuperMethod(table, methodName)
    local mt = getmetatable(table)
    local method = nil
    while mt and not method do
        method = mt[methodName]
        if not method then
            local index = mt.__index
            if index and type(index) == "function" then
                method = index(mt, methodName)
            elseif index and type(index) == "table" then
                method = index[methodName]
            end
        end
        mt = getmetatable(mt)
    end
    return method
end

-- 添加图片
-- G_addSp(self.bgLayer, ccp(100,y) "blueBg.png", ccp(0,0.5))
function G_addSp3(parent, posTb, pic, ptb)
    ptb = ptb or {}
    local callFun = ptb.callFun or function()end
    
    local sp
    if ptb.isgray == true then
        sp = GraySprite:createWithSpriteFrameName(pic)
    elseif ptb.noTouch then
        sp = CCSprite:createWithSpriteFrameName(pic)
    else
        sp = LuaCCSprite:createWithSpriteFrameName(pic, function (object, name, tag)
            if ptb.clickWait then
                PlayEffect(audioCfg.mouseClick)
                if not ptb.noWait then
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                end
            end
            callFun(object, name, tag)
        end)
    end
    sp:setAnchorPoint(ptb.anchorCcp or ccp(0, 0))
    sp:setPosition(posTb)
    sp:setOpacity(ptb.opacity or 255)
    sp:setScale(ptb.scale or 1)
    if ptb.rotate then
        sp:setRotation(ptb.rotate)
    end
    if ptb.scaleX then
        sp:setScaleX(ptb.scaleX)
    end
    if ptb.scaleY then
        sp:setScaleY(ptb.scaleY)
    end
    if ptb.flipX then
        sp:setFlipX(ptb.flipX)
    end
    if ptb.flipY then
        sp:setFlipY(ptb.flipY)
    end
    if ptb.size then
        sp:setContentSize(ptb.size)
    end
    sp:setTag(ptb.tag or 0)
    local zorder = ptb.zorder or 0
    if ptb.childNum then
        zorder = ptb.childNum
    end
    parent:addChild(sp, zorder)
    
    if ptb.isOneOne then
        local frame, animation
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
        sp:setBlendFunc(blendFunc)
    end
    
    if ptb.layerNum and ptb.isgray ~= true and (not ptb.noTouch) then
        sp:setTouchPriority(-(ptb.layerNum - 1) * 20 - (ptb.touchNum or 3))
    end
    if ptb.priority and ptb.isgray ~= true and (not ptb.noTouch) then
        sp:setTouchPriority(ptb.priority)
    end
    if ptb.color then
        sp:setColor(ptb.color)
    end
    if ptb.visible ~= nil then
        sp:setVisible(ptb.visible)
    end
    return sp
end

function G_showNumberChangeCT(oldPower, newPower)
    if oldPower and newPower then
        if oldPower == newPower then
            do return end
        end

        local powerChangedNum = newPower - oldPower
        
        local powerChangeLayer = G_powerChangeLayer
        if powerChangeLayer and tolua.cast(powerChangeLayer, "CCLayer") then
            powerChangeLayer:stopAllActions()
            powerChangeLayer:removeFromParentAndCleanup(true)
            G_powerChangeLayer = nil
        end
        powerChangeLayer = CCLayer:create()
        sceneGame:addChild(powerChangeLayer, 120)
        G_powerChangeLayer = powerChangeLayer

        local powerArea = G_addSp(powerChangeLayer, ccp(G_SW * 0.5, G_SH * 0.5), "crazytank_power_popbg.png", {anchorCcp = ccp(0.5, 0.5), zorder = 1, opacity = 255})

        local oldPowerLb = G_addBMLb(powerArea, ccp(110, G_getH(powerArea)/2), G_getNumberString(oldPower), G_CrazytankPowerFontSrc, 22, {anchorCcp = Anchor.MiddleLeft, scale = 0.7})
        local diff = G_getNumberString(powerChangedNum)
        local fontName,picName
        if(powerChangedNum > 0)then
            picName = "crazytank_FCup.png"
            diff = string.format("+%s", G_getNumberString(powerChangedNum))
            fontName = G_CrazyBattleGreenFontSrc
        else
            picName = "crazytank_FCdown.png"
            fontName = G_CrazyBattleRedFontSrc
        end
        local diffPowerLb = G_addBMLb(powerArea, ccp(165, G_getH(powerArea) + 15), diff, fontName, 22, {anchorCcp = ccp(0,0.5), scale = 0.68})
        local diffPowerSp = G_addSp(powerArea, ccp(175, G_getH(powerArea) + 15), picName, {anchorCcp = ccp(1, 0.5), zorder = 1, opacity = 255})

        powerArea:setScale(0.3)

        local ft = 0.1
        local arr = CCArray:create()
        arr:addObject(CCSpawn:createWithTwoActions(CCMoveBy:create(ft, ccp(0, 20)),CCScaleTo:create(ft, 1.15)))
        arr:addObject(CCScaleTo:create(ft, 1))
        powerArea:runAction(CCSequence:create(arr))

        powerChangeLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(2.0), CCCallFunc:create(function ( ... )

            local fadeInterval = 0.3

            oldPowerLb:runAction(CCFadeTo:create(fadeInterval, 0))
            diffPowerSp:runAction(CCFadeTo:create(fadeInterval, 0))
            powerArea:runAction(CCFadeTo:create(fadeInterval, 0))
            diffPowerLb:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(fadeInterval, 0), CCCallFunc:create(function ( ... )

                powerArea:stopAllActions()
                powerChangeLayer:stopAllActions()
                powerChangeLayer:removeFromParentAndCleanup(true)
                powerChangeLayer = nil
                G_powerChangeLayer = nil

            end)))

        end)))

        -- for k, v in pairs(G_SmallDialogDialogTb) do
        --     if v and v.type == "powerchangeeffect" and v.close then
        --         v:close()
        --     end
        -- end
        -- local oldpower = tonumber(oldNum)
        -- local newpower = tonumber(newNum)
        -- local function onShowPowerChange()
        --     smallDialog:showPowerChangeEffect(oldpower, newpower)
        -- end
        -- local callFunc = CCCallFunc:create(onShowPowerChange)
        -- local delay = CCDelayTime:create(0.5)
        -- local acArr = CCArray:create()
        -- acArr:addObject(delay)
        -- acArr:addObject(callFunc)
        -- local seq = CCSequence:create(acArr)
        -- sceneGame:runAction(seq)
    end
end

--每日二次确认
function G_dailyConfirm(funcKey, confirmStr, callback, layerNum, operateTime,addShowType)
    local function confirm()
        if callback then
            callback()
        end
    end
    --更新二次确认弹板时间
    local function changeFlag(sbFlag)
        local serverTime = operateTime or base.serverTime
        local sValue = serverTime .. "_" .. sbFlag
        G_changePopFlag(funcKey, sValue)
    end
    if G_isPopBoard(funcKey) then
        G_showSecondConfirm(layerNum, true, true, getlocal("dialog_title_prompt"), confirmStr, true, confirm, changeFlag, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil,addShowType)
    else
        confirm()
    end
end

--疯狂小队小弹板1，有标题栏和关闭按钮的
function G_CreateCrazytank_SmallDialog1(size, titleCfg, closeCallback, layerNum, ptb)
    local param = ptb or {}
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_sdcommonBg.png", CCRect(0, 65, 546, 2), function ( ... ) end)
    dialogBg:setContentSize(CCSizeMake(546, size.height))
	if param.tvForbidCfg then -- 需要配置坐标和触摸优先级 例如：{ {300,20}, 5} 300为顶部Y坐标 20为底部Y坐标 5为触摸优先级系数
		local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
		topForbidSp:setContentSize(CCSizeMake(546,size.height))
		topForbidSp:setTouchPriority(-(layerNum - 1) * 20 - param.tvForbidCfg[2])
		topForbidSp:setAnchorPoint(ccp(0.5, 0))
		topForbidSp:setPosition(546/2,param.tvForbidCfg[1][1])
		topForbidSp:setVisible(false)
		dialogBg:addChild(topForbidSp)

		local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
		bottomForbidSp:setContentSize(CCSizeMake(546,size.height))
		bottomForbidSp:setTouchPriority(-(layerNum - 1) * 20 - param.tvForbidCfg[2])
		bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
		bottomForbidSp:setPosition(546/2,param.tvForbidCfg[1][2])
		bottomForbidSp:setVisible(false)
		dialogBg:addChild(bottomForbidSp)
	end

    if param.addBlackBg == true then
        local touchNum = param.touchNum or 1
        dialogBg:setTouchPriority(- (layerNum - 1) * 20 - touchNum)
        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()
            if closeCallback and type(closeCallback) == "function" then
                closeCallback()
            end
        end)
        touchDialogBg:setTouchPriority(- (layerNum - 1) * 20 - (touchNum - 1))
        touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        touchDialogBg:setOpacity(param.bgOpacity or 255*0.6)
        touchDialogBg:setPosition(getCenterPoint(dialogBg))
        dialogBg:addChild(touchDialogBg,-1)
    end

    local titleStr, titleColor, titleFontSize, titleShadowColor = titleCfg[1], titleCfg[2] or G_ColorWhite, titleCfg[3] or 28, titleCfg[4] or G_ColorBlack

    local titleLb = G_addLb(dialogBg, ccp(30, G_getH(dialogBg) - 26), titleStr, titleFontSize, {anchorCcp = ccp(0, 0.5), fColor= titleColor, childNum = 2})
    local titleLbShadow = G_addLb(dialogBg, ccp(30, G_getH(dialogBg) - 28), titleStr, titleFontSize, {anchorCcp = ccp(0, 0.5), fColor= titleShadowColor, childNum = 1})

    local usePos = ccp(G_getW(dialogBg) - 25, G_getH(dialogBg) - 26)
    local closeBtn, closeMenu = G_createBotton(dialogBg, ccp(G_getW(dialogBg) - 30, G_getH(dialogBg) - 26), {}, "crazytank_closeBtn2.png", "crazytank_closeBtn2_Down.png", "crazytank_closeBtn2.png", function ()

        if closeCallback and type(closeCallback) == "function" then
            closeCallback()
        end

    end, 1, -(layerNum - 1) * 20 - 10, 3)

    local closeSp = G_addSp(dialogBg, usePos, "crazytank_closeBtn2.png",{anchorCcp = ccp(0.5, 0.5), callFun = function ( ... )

        if closeCallback and type(closeCallback) == "function" then
            closeCallback()
        end
        
    end, priority = -(layerNum - 1) * 20 - 8, clickWait = true, scale = 2, opacity = 0})

    return dialogBg, titleLb, closeBtn, closeMenu, titleLbShadow
end

--疯狂小队小弹板2，无标题标题栏和关闭按钮的
function G_CreateCrazytank_SmallDialog2(size, closeCallback, layerNum, ptb)
    local param = ptb or {}
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_sdbg1.png", CCRect(185, 80, 2, 2), function ( ... ) end)
    dialogBg:setContentSize(size)
    if param.addBlackBg == true then
        local touchNum = param.touchNum or 1
        dialogBg:setTouchPriority(- (layerNum - 1) * 20 - touchNum)
        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()
            if closeCallback and type(closeCallback) == "function" then
                closeCallback()
            end
        end)
        touchDialogBg:setTouchPriority(- (layerNum - 1) * 20 - (touchNum - 1))
        touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        touchDialogBg:setOpacity(param.bgOpacity or 255*0.6)
        touchDialogBg:setPosition(getCenterPoint(dialogBg))
        dialogBg:addChild(touchDialogBg,-1)
    end
    local usePos = ccp(G_getW(dialogBg) - 25, G_getH(dialogBg) - 28)
    local closeBtn, closeMenu = G_createBotton(dialogBg, usePos, {}, "crazytank_closeBtn1.png", "crazytank_closeBtn1_Down.png", "crazytank_closeBtn1.png", function ()

        if closeCallback and type(closeCallback) == "function" then
            closeCallback()
        end

    end, 1, -(layerNum - 1) * 20 - 6, 3, nil, ccp(0.5, 0.5))
    
    local closeSp = G_addSp(dialogBg, usePos, "crazytank_closeBtn1.png",{anchorCcp = ccp(0.5, 0.5), callFun = function ( ... )

        if closeCallback and type(closeCallback) == "function" then
            closeCallback()
        end

    end, priority = -(layerNum - 1) * 20 - 5, clickWait = true, scale = 1.5, opacity = 0})

    return dialogBg, closeBtn, closeMenu
end

--疯狂小队小弹板3，有标题栏和关闭按钮的
function G_CreateCrazytank_SmallDialog3(size, titleCfg, closeCallback, layerNum, ptb)
    local param = ptb or {}
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_sdbg2.png", CCRect(242, 60, 2, 2), function ( ... ) end)
    dialogBg:setContentSize(size)
    if param.addBlackBg == true then
        local touchNum = param.touchNum or 1
        dialogBg:setTouchPriority(- (layerNum - 1) * 20 - touchNum)
        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()
            if closeCallback and type(closeCallback) == "function" then
                closeCallback()
            end
        end)
        touchDialogBg:setTouchPriority(- (layerNum - 1) * 20 - (touchNum - 1))
        touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        touchDialogBg:setOpacity(param.bgOpacity or 255*0.6)
        touchDialogBg:setPosition(getCenterPoint(dialogBg))
        dialogBg:addChild(touchDialogBg,-1)
    end

    local titleStr, titleColor, titleFontSize = titleCfg[1], titleCfg[2] or G_ColorWhite, titleCfg[3] or 24

    local titleLb = G_addLb(dialogBg, ccp(G_getW(dialogBg) * 0.5, G_getH(dialogBg) - 17), titleStr, titleFontSize, {anchorCcp = ccp(0.5, 0.5), zorder = 1,  fColor= titleColor})

    local usePos = ccp(G_getW(dialogBg) - 30, G_getH(dialogBg) - 17)
    local closeBtn, closeMenu = G_createBotton(dialogBg, ccp(G_getW(dialogBg) - 30, G_getH(dialogBg) - 17), {}, "crazytank_closeBtn2.png", "crazytank_closeBtn2_Down.png", "crazytank_closeBtn2.png", function ()

        if closeCallback and type(closeCallback) == "function" then
            closeCallback()
        end

    end, 1, -(layerNum - 1) * 20 - 10, 3)

    local closeSp = G_addSp(dialogBg, usePos, "crazytank_closeBtn2.png",{anchorCcp = ccp(0.5, 0.5), callFun = function ( ... )

        if closeCallback and type(closeCallback) == "function" then
            closeCallback()
        end
        
    end, priority = -(layerNum - 1) * 20 - 8, clickWait = true, scale = 2, opacity = 0})

    return dialogBg, titleLb, closeBtn, closeMenu
end

function G_addScale9Sp2(parent, posTb, pic, rect, sizeMake, ptb)
    ptb = ptb or {}
    local layerNum = ptb.layerNum or nil
    local callFun = ptb.callFun or function()end
    local zorder = ptb.childNum or 0
    if ptb.zorder then
        zorder = ptb.zorder
    end
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(pic, rect, function (object, name, tag)
                        if ptb.clickWait then
                            PlayEffect(audioCfg.mouseClick)
                            if G_checkClickEnable() == false then
                                do return end
                            else
                                base.setWaitTime = G_getCurDeviceMillTime()
                            end
                        end
                        callFun(object, name, tag)
                    end)
    backSprie:setAnchorPoint(ptb.anchorCcp or ccp(0, 0))
    backSprie:setContentSize(sizeMake)
    
    backSprie:setOpacity(ptb.opacity or 255)
    backSprie:setTag(ptb.tag or 0)
    if ptb.rotate then
        backSprie:setRotation(ptb.rotate)
    end
    if posTb then
        backSprie:setPosition(posTb)
    end
    if parent then
        parent:addChild(backSprie, zorder)
    end
    
    if ptb.scaleX then
        backSprie:setScaleX(ptb.scaleX)
    end
    if ptb.scaleY then
        backSprie:setScaleY(ptb.scaleY)
    end
    
    if ptb.scale then
        backSprie:setScale(ptb.scale)
    end
    
    if layerNum then
        backSprie:setTouchPriority(-(layerNum - 1) * 20 - (ptb.touchNum or 3))
    end
    if ptb.priority then
        backSprie:setTouchPriority(ptb.priority)
    end
    return backSprie
end

function G_isTableviewNull(tv)
    if not tv or tolua.isnull(tv) or (not tolua.cast(tv, "LuaCCTableView")) then
        return true
    end

    local tableview = tolua.cast(tv, "LuaCCTableView")
    if not tableview.reloadData or not type(tableview.reloadData) == "function" then
        return true
    end
    if not tableview.getScrollEnable or not type(tableview.getScrollEnable) == "function" then
        return true
    end
    if not tableview.getIsScrolled or not type(tableview.getIsScrolled) == "function" then
        return true
    end
    if not tableview.recoverToRecordPoint or not type(tableview.recoverToRecordPoint) == "function" then
        return true
    end
    if not tableview.getRecordPoint or not type(tableview.getRecordPoint) == "function" then
        return true
    end

    return false
end

function G_addWrapLb2(parent, posTb, str, fsize, width, ptb, height)
    ptb = ptb or {}
    local fColor = ptb.fColor or nil
    local lbType = ptb.lbType or "left"
    
    local alignmentType = kCCTextAlignmentLeft
    if lbType == "left" then
        alignmentType = kCCTextAlignmentLeft
    elseif lbType == "center" then
        alignmentType = kCCTextAlignmentCenter
    elseif lbType == "right" then
        alignmentType = kCCTextAlignmentRight
    end
    local hAlignment, vAlignment = alignmentType,kCCVerticalTextAlignmentTop
    if ptb.hAlignment then
        hAlignment = ptb.hAlignment
    end
    if ptb.vAlignment then
        vAlignment = ptb.vAlignment
    end
    local fontName
    if ptb.bold then
        fontName = "Helvetica-bold"
    end
    local zorder = ptb.childNum or 0
    if ptb.zorder then
        zorder = ptb.zorder
    end
    
    local wLb = GetTTFLabelWrap(str, fsize, CCSizeMake(width, height or 0), hAlignment, vAlignment, fontName)
    wLb:setAnchorPoint(ptb.anchorCcp or ccp(0, 0.5))
    wLb:setPosition(posTb)
    wLb:setOpacity(ptb.opacity or 255)
    parent:addChild(wLb, zorder)
    if ptb.tag then
        wLb:setTag(ptb.tag)
    end
    if fColor then
        wLb:setColor(fColor)
    end
    
    return wLb
end

function string.split(str, delimiter)
	local result = {}
	local from = 1
	local delim_from, delim_to = string.find(str, delimiter, from)
  
	while delim_from do
	  table.insert( result, string.sub(str, from, delim_from - 1))
	  from  = delim_to + 1
	  delim_from, delim_to = string.find(str, delimiter, from)
	end
  
	table.insert(result, string.sub(str, from))
  
	return result
  end
	
  --加奖励
--rewardList：前端执行FormatItem后的奖励列表
--sr : 是服务端传接口操作后返回的奖励数据。用于判断后端是否在本次同步奖励数据，如果同步前端无需再对奖励做处理。
function G_takeReward(rewardList, sr, srtip)
    if rewardList == nil or type(rewardList) ~= "table" then
        do return end
    end
    for k, v in pairs(rewardList) do
        local srFlag = false
        if v.type == "h" and v.eType == "s" then --将领魂魄需要判断是否需要转换
            if sr and sr.hero then
                if sr.bag == nil then --没有返背包数据的话得判断是否需要转换铁十字勋章
                    local hid = heroCfg.soul2hero[v.key]
                    if hid and heroVoApi:heroHonorIsOpen() == true and heroVoApi:getIsHonored(hid) == true then
                        local pid = heroCfg.getSkillItem
                        local id = (tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                        bagVoApi:addBag(id, tonumber(v.num))
                    end
                end
            else --如果后端没有返魂魄数据则直接加魂魄，该方法内部有转铁十字勋章的处理
                heroVoApi:addSoul(v.key, tonumber(v.num))
            end
            srFlag = true
        elseif sr and type(sr) == "table" and ((v.type == "p" and sr.bag) or (v.type == "o" and sr.troops and sr.troops.troops) or (v.type == "e" and sr.accessory) or (v.type == "u" and sr.userinfo) or (v.type == "ct" and sr.crazytank)) then
            srFlag = true
        end
        if srFlag == false then --如果服务器没有返回对应模块的最新数据则前端自己加奖励
            if v.type == "e" then --配件碎片和材料
                G_addPlayerAward(v.type, v.key, v.id, v.num, nil, true)
            else
                G_addPlayerAward(v.type, v.key, v.id, v.num)
            end
        end
    end
    if srtip == true then
        G_showRewardTip(rewardList)
    end
end

--点击屏幕继续的文字提示（也可以加别的提示）
function G_addArrowPrompt(parent, promptStr, lbPosy)
    if parent == nil then
        do return end
    end
    local clickLbPosy = lbPosy or - 80
    local promptStr = promptStr or getlocal("click_screen_continue")
    local tmpLb = GetTTFLabel(promptStr, 25)
    local clickLb = GetTTFLabelWrap(promptStr, 25, CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    clickLb:setPosition(ccp(parent:getContentSize().width / 2, clickLbPosy))
    parent:addChild(clickLb)
    local arrowPosx1, arrowPosx2
    local realWidth, maxWidth = tmpLb:getContentSize().width, clickLb:getContentSize().width
    if realWidth > maxWidth then
        arrowPosx1 = parent:getContentSize().width / 2 - maxWidth / 2
        arrowPosx2 = parent:getContentSize().width / 2 + maxWidth / 2
    else
        arrowPosx1 = parent:getContentSize().width / 2 - realWidth / 2
        arrowPosx2 = parent:getContentSize().width / 2 + realWidth / 2
    end
    local smallArrowSp1 = CCSprite:createWithSpriteFrameName("lhlj_smallGreenArrow.png")
    smallArrowSp1:setPosition(ccp(arrowPosx1 - 15, clickLbPosy))
    parent:addChild(smallArrowSp1)
    local smallArrowSp2 = CCSprite:createWithSpriteFrameName("lhlj_smallGreenArrow.png")
    smallArrowSp2:setPosition(ccp(arrowPosx1 - 25, clickLbPosy))
    parent:addChild(smallArrowSp2)
    smallArrowSp2:setOpacity(100)
    local smallArrowSp3 = CCSprite:createWithSpriteFrameName("lhlj_smallGreenArrow.png")
    smallArrowSp3:setPosition(ccp(arrowPosx2 + 15, clickLbPosy))
    parent:addChild(smallArrowSp3)
    smallArrowSp3:setRotation(180)
    local smallArrowSp4 = CCSprite:createWithSpriteFrameName("lhlj_smallGreenArrow.png")
    smallArrowSp4:setPosition(ccp(arrowPosx2 + 25, clickLbPosy))
    parent:addChild(smallArrowSp4)
    smallArrowSp4:setOpacity(100)
    smallArrowSp4:setRotation(180)
    
    local space = 20
    smallArrowSp1:runAction(G_actionArrow(1, space))
    smallArrowSp2:runAction(G_actionArrow(1, space))
    smallArrowSp3:runAction(G_actionArrow(-1, space))
    smallArrowSp4:runAction(G_actionArrow(-1, space))

    return clickLb
end

function G_showNewPropInfo(layerNum, istouch, isuseami, callBack, propItem, hideNum, addStr, addStrColor, specialUse, isShow)
    require "luascript/script/game/scene/gamedialog/newPropShowSmallDialog"
    local propInFoDia = newPropShowSmallDialog:showPropInfo(layerNum, istouch, isuseami, callBack, propItem, hideNum, addStr, addStrColor, specialUse, isShow)
    return propInFoDia
end

--创建滑动条
--bgFile：滑动条背景资源
--progressFile：滑动条资源
--thumbFile：滑动块资源
--handler：滑动回调
function G_addSlider(parent, posTb, callFun, extra)
    extra = extra or {}
    local minValue, maxValue = extra.minValue or 0, extra.maxValue or 9999999 --最小值，最大值
    local startValue = extra.startValue or 0 --初始值
    local priority = extra.priority or - 1
    
    local function sliderTouch(handler, object)
        local count = math.floor(object:getValue())
        if callFun and type(callFun) == "function" then
            callFun(count)
        end
    end
    local addSp,minusSp = "newUI_plusBtn.png","newUI_minBtn.png"
    if extra.isCrazyTank == true then
        extra.bgFile = "crazytank_newPron2.png"
        extra.progressFile = "crazytank_newPron1.png"
        extra.thumbFile = "crazytank_newGrayBarBtn.png"
        addSp = "crazytank_newPlus.png"
        minusSp = "crazytank_newMineus.png"
    end

	if extra.addSp then
        addSp = extra.addSp
    end

    if extra.minusSp then
        minusSp = extra.minusSp
    end

    local spBg = CCSprite:createWithSpriteFrameName(extra.bgFile or "newUI_proBkg6.png")
    local spPr = CCSprite:createWithSpriteFrameName(extra.progressFile or "newUI_pro6.png")
    local spThumb = CCSprite:createWithSpriteFrameName(extra.thumbFile or "newUI_pro3.png")
    
    local ctrlSlider = LuaCCControlSlider:create(spBg, spPr, spThumb, sliderTouch)
    ctrlSlider:setTouchPriority(priority)
    ctrlSlider:setIsSallow(true)
    ctrlSlider:setAnchorPoint(Anchor.MiddleCenter)
    ctrlSlider:setMinimumValue(minValue)
    ctrlSlider:setMaximumValue(maxValue)
    ctrlSlider:setValue(startValue)
    ctrlSlider:setScale(extra.scale or 1)

    local slider = G_addScale9Sp(parent, posTb, "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(ctrlSlider, true), G_getH(ctrlSlider, true)), {anchorCcp = extra.anchorCcp or Anchor.MiddleCenter, opacity = 0, zorder = extra.zorder})
    ctrlSlider:setPosition(getCenterPoint(slider))
    slider:addChild(ctrlSlider)
    
    local rect = CCSizeMake(50, 45)
    
    local function touchAdd()
        ctrlSlider:setValue(math.floor(ctrlSlider:getValue() + 1))
    end
    
    local function touchMinus()
        if ctrlSlider:getValue() - 1 >= 0 then
            ctrlSlider:setValue(math.floor(ctrlSlider:getValue() - 1))
        end
    end
    
    local addSp = G_addSp3(slider, ccp(G_getPx(ctrlSlider) + G_getW(slider) * 0.5 + 20, G_getPy(ctrlSlider)), addSp, {anchorCcp = Anchor.MiddleLeft, scale = extra.scale})
    
    G_addScale9Sp2(slider, ccp(G_getPx(addSp), G_getPy(addSp)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), rect, {anchorCcp = Anchor.MiddleLeft, opacity = 0, priority = priority, callFun = touchAdd})
    
    local minusSp = G_addSp3(slider, ccp(G_getPx(ctrlSlider) - G_getW(slider) * 0.5 - 20, G_getPy(ctrlSlider)), minusSp, {anchorCcp = Anchor.MiddleRight, scale = extra.scale})
    
    G_addScale9Sp2(slider, ccp(G_getPx(minusSp), G_getPy(minusSp)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), rect, {anchorCcp = Anchor.MiddleRight, opacity = 0, priority = priority, callFun = touchMinus})
    
	if extra and extra.hideBtn then
        addSp:setVisible(false)
        minusSp:setVisible(false)
    end

    return slider, ctrlSlider,spPr
end

function hideMainUI()
	if portScene.clayer~=nil then
		if sceneController.curIndex==0 then
			portScene:setHide()
		elseif sceneController.curIndex==1 then
			mainLandScene:setHide()
		elseif sceneController.curIndex==2 then
			worldScene:setHide()
		end
		mainUI:setHide()
	end
end

--获取一个精灵的世界坐标和尺寸（默认中心点坐标）,用于教学引导获取显示元素的坐标和尺寸(anchorFlag--> 1：左下角)
function G_getSpriteWorldPosAndSize(sprite, anchorFlag, parent)
    if sprite == nil then
        return nil, nil
    end
    local worldPos = sprite:getParent():convertToWorldSpace(ccp(sprite:getPosition()))
    if parent then
        worldPos = parent:convertToWorldSpace(ccp(sprite:getPosition()))
    end
    local size = sprite:getContentSize()
    local scaleX, scaleY = sprite:getScaleX(), sprite:getScaleY()
    local width, height = size.width * scaleX, size.height * scaleY
    local anchor = sprite:getAnchorPoint()
    local x, y = worldPos.x + width * (0.5 - anchor.x), worldPos.y + height * (0.5 - anchor.y)
    if anchorFlag and anchorFlag == 1 then
        x, y = (x - width * 0.5), (y - height * 0.5)
    end
    print("x,y,width,height---》".."{"..x..","..y..","..width..","..height.."}")
    return x, y, width, height
end

--获取格式化之后的道具描述
function G_getItemDesc(item)
    local desc = ""
     if item.finalDesc == true then
        desc = item.desc
    elseif((item.type == "w" and item.eType == "f") or (item.eType == "c" and item.type == "w"))then
        desc = item.desc
    elseif item.noLocal then
        desc = item.desc
    elseif item.type == "rc" and item.eType == "c" then
        desc = rcenterVoApi:getCardDesc(item)
    elseif item.type == "am" and item.key ~= "exp" then
        desc = item.desc
    elseif item.descParms then
        desc = getlocal(item.desc,item.descParms)
    else
        if (tonumber(item.id) and item.id > 4819 and item.id < 4828) or (tonumber(item.id) and propCfg["p"..item.id] and propCfg["p"..item.id].composeGetProp) then
            desc = getlocal(item.desc, {propCfg["p"..item.id].composeGetProp[1]})
        elseif (item.id == 5042 or item.id == 5043 or item.id == 5044) and militaryOrdersVoApi then --军令特权钥匙
            desc = getlocal(item.desc, {militaryOrdersVoApi:getItemDescParamById(item.id)})
        else
            if item.iext and item.iext.finalDesc then
                desc = item.desc
            else
                desc = getlocal(item.desc)
            end
        end
    end

    return desc
end

function G_table_contains(table, value)
    for _, v in pairs(table) do
        if v == value then return true end
    end
    return false
end

function G_table_valueByKey(table, value)
    for k, v in pairs(table) do
        if v == value then return k end
    end
end

--获取功能配置
function G_getConfig(key, active)
    local arr = string.split(key, "%.")
    if #(arr) < 1 then return nil end
    
    local rf
    if active then
        rf = require("luascript/script/config/gameconfig/activity/"..arr[1])
    else
        rf = require("luascript/script/config/gameconfig/"..arr[1])
    end
    if not rf then
        rf = _G[arr[1]]
    end
    
    if arr[2] then
        return rf[arr[2]]
    end

    return rf
end

function G_contains_key(table, key)
    for k, v in pairs(table) do
        if k == key then return true end
    end
    return false
end

function G_contains_value(table, value)
    for k, v in pairs(table) do
        if v == value then return true end
    end
    return false
end

function G_addMenuInfo2(parent, layerNum, pos, tabStr, colorTab, scale, strSize, YCallback, newImage, newT, ptb)
    ptb = ptb or {}
    local function touchInfo()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if YCallback then
            YCallback()
            return
        end
        if strSize == nil then
            strSize = 28
        end
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, layerNum + 1, tabStr, strSize, colorTab)
        sceneGame:addChild(dialog, layerNum + 1)
    end
    -- local pic, downPic = "i_sq_Icon1.png", "i_sq_Icon2.png"
    -- if newImage then
    --     pic, downPic = "i_sq_Icon1.png", "i_sq_Icon2.png"
    -- else
        pic, downPic = "BtnInfor.png", "BtnInfor_Down.png"
    -- end
    if ptb.pic and ptb.downPic then
        pic, downPic = ptb.pic, ptb.downPic
    end
    local menuItem = GetButtonItem(pic, downPic, downPic, touchInfo, 11, nil, nil)
    if scale then
        menuItem:setScale(scale)
    end
    local menu = CCMenu:createWithItem(menuItem)
    menu:setPosition(pos)
    local useT = newT or 4
    menu:setTouchPriority(-(layerNum - 1) * 20 - useT)
    if ptb.priority then
        menu:setTouchPriority(ptb.priority)
    end
    local zorder = ptb.zorder or 3
    if ptb.childNum then
        zorder = ptb.childNum
    end
    parent:addChild(menu, zorder)
    return menu, menuItem
end

--重新加载lua模块
--@moduleName<string> : 要重新加载的模块名
--@tableName<string> :  要重新加载的表名
function G_reloadModule(moduleName, tableName)
    if type(tableName) == "string" then
        _G[tableName] = nil
    end
    if type(moduleName) == "string" then
        _G.package.loaded[moduleName] = nil
        require(moduleName)
    end
end

-- 解析道具配置的新方法，从global的getItem()过来的，以后新的道具类型别在global里面加了
function G_getItem2(pType,key,num)
	local name,pic,desc,id,index,eType,equipId,iconbg,mpic,descParam
	local otherPTypeTb = {pfzm=1, ylbd=1, yzrq=1, cskf=1, ybtz=1, lhgf=1, dxwj=1, xyc=1, shiparc=1, zjql=1, spy=1, stxd=1, svip=1, tzjh=1, rqxt=1, gdxy=1, slht=1}
	if pType == "kingBattle" or pType == "kb" then
		name = getlocal("kingBattle_propName_"..key)
		desc = "kingBattle_propDesc_"..key
		pic = "kingBattle_propIcon_"..key..".png"
		iconbg = "iconBg_blue.png"
		if key == "p1" then
			iconbg = "iconBg_purple.png"
		end
	elseif pType == "st" then
		name = getlocal("strategyCenter_propName_"..key)
		desc = "strategyCenter_propDesc_"..key
		pic = "item_prop_7311.png"
		iconbg = "iconBg_blue.png"
		if key == "exp2" then
			pic = "item_prop_7312.png"
		elseif key == "exp3" then
			pic = "sc_hero_exp_s2.png"
		elseif key == "exp4" then
			pic = "sc_hero_exp_s.png"
		end
	elseif pType == "openyear2024" then
		name = getlocal("ac_openyear2024_name_"..key)
		desc = "ac_openyear2024_desc_"..key
		pic = "ac_openyear2024_prop_"..key..".png"  
		if key == "a2" then
			iconbg = "iconBg_purple.png"
		else
			iconbg = "iconBg_orange.png"
		end
	elseif pType == "lpbx" then
		name = getlocal("ac_lpbx_"..key .. "_name")
		desc = "ac_lpbx_" ..key .. "_desc"
		pic = "ac_lpbx_prop_"..key..".png"
		iconbg = "iconBg_orange.png"
	elseif pType == "jyzdy" then
		name = getlocal("ac_jyzdy_"..key .. "_name")
		desc = "ac_jyzdy_" ..key .. "_desc"
		pic = "ac_jyzdy_prop_"..key..".png"
		iconbg = "iconBg_orange.png"
	elseif pType == "fshh" then
		name = getlocal("ac_fshh_"..key .. "_name")
		desc = "ac_fshh_" ..key .. "_desc"
		pic = "ac_fshh_"..key.."_icon.png"
		iconbg = "iconBg_orange.png"
    elseif pType == "qbqq" then
		name = getlocal("ac_qbqq_"..key .. "_name")
		desc = "ac_qbqq_" ..key .. "_desc"
		pic = "ac_qbqq_"..key.."_icon.png"
		iconbg = "iconBg_orange.png"
	elseif pType == "ddp" then
		name = getlocal("ac_ddp_"..key .. "_name")
		desc = "ac_ddp_" ..key .. "_desc"
		pic = "ac_ddp_"..key.."_icon.png"
		iconbg = "iconBg_orange.png"
	elseif pType == "jdgf" then
		name = getlocal("ac_jdgf_"..key .. "_name")
		desc = "ac_jdgf_" ..key .. "_desc"
		pic = "ac_jdgf_"..key.."_icon.png"
		iconbg = "iconBg_orange.png"
	elseif pType == "bzld"then
		name = getlocal("ac_bzld_"..key .. "_name")
		desc = "ac_bzld_" ..key .. "_desc"
		pic = "ac_bzld_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "qxzz" then
		name = getlocal("ac_qxzz_"..key .. "_name")
		desc = "ac_qxzz_" ..key .. "_desc"
		pic = "ac_qxzz_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "qdjm"then
		name = getlocal("ac_qdjm_"..key .. "_name")
		desc = "ac_qdjm_" ..key .. "_desc"
		pic = "ac_qdjm_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "ksdb"then
		name = getlocal("ac_ksdb_"..key .. "_name")
		desc = "ac_ksdb_" ..key .. "_desc"
		pic = "ac_ksdb_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "ccmz"then
		name = getlocal("ac_ccmz_"..key .. "_name")
		desc = "ac_ccmz_" ..key .. "_desc"
		pic = "ac_ccmz_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "xyggq" then
		name = getlocal("ac_xyggq_"..key .. "_name")
		desc = "ac_xyggq_" ..key .. "_desc"
		pic = "ac_xyggq_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"	
	elseif pType == "jwdj" then
		name = getlocal("ac_jwdj_"..key .. "_name")
		desc = "ac_jwdj_" ..key .. "_desc"
		pic = "ac_jwdj_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "cwzs" then
		name = getlocal("ac_cwzs_"..key .. "_name")
		desc = "ac_cwzs_" ..key .. "_desc"
		pic = "ac_cwzs_"..key.."_icon.png"
		iconbg = "iconBg_orange.png"
	elseif pType == "lhlj" then
        name = getlocal("ac_lhlj_"..key .. "_name")
        desc = "ac_lhlj_" ..key .. "_desc"
        pic = "ac_lhlj_item_"..key..".png"
        local propData = acLhljBoxVoApi:getPropsCfg(key)
        iconbg = "lhlj_item_bkg7.png"
        if propData and propData.iconBg then
			-- iconbg = "lhlj_item_bkg" .. quality ..  ".png"
			iconbg = propData.iconBg
        end
	elseif pType == "tr" then
        name = acLhljBoxVoApi:getShipName(key)
	elseif pType == "shipFormation" or pType == "sft" then		--舰队编制
		name = getlocal("shipformation_"..key .. "_name")
		desc = "shipformation_" ..key .. "_desc"
		pic = "shipFormation_"..key.."_icon.png"
		iconbg = "iconBg_orange.png"
		if string.match(key, "^g") == "g" then --宝石碎片
			name = getlocal("shipFormation_"..key .. "_name")
			desc = "shipformation_" ..key .. "_desc"
			local cfg = shipFormationVoApi:getGemCfg(key)
			if cfg and cfg.quality then
				iconbg= G_iconBkg_new_tb[cfg.quality]
			end
		end 
		if string.match(key, "^f") == "f" then --宝石碎片
			local cfg = shipFormationVoApi:getGfCfg(key)
			if cfg and cfg.quality then
				iconbg= G_iconBkg_new_tb[cfg.quality]
			end
		end 
		if string.match(key, "^p") == "p" then --系统道具
			local cfg = shipFormationVoApi:getProCfg(key)
			if cfg and cfg.quality then
				iconbg= G_iconBkg_new_tb[cfg.quality]
			end
		end
	elseif pType=="gs" or (pType == "g" and string.sub(key, 1, 2) == "sz") then --挂机玩法 技能
		local skillId = RemoveFirstChar(key)
		if (pType == "g" and string.sub(key, 1, 2) == "sz") then
			skillId = string.sub(key, 3)
		end
        local TACfg = tankAdventureVoApi:getCfg()
        pic =  "tankAdventure_skillIcon_"..skillId..".png" 
        local nameKey =  "tankAdventure_skillName_" .. skillId
        name = getlocal(nameKey)
        desc = "  "
        local quality = 1
        for k,v in pairs(TACfg.skillslist) do
            if v.id == tonumber(skillId) then
                quality = v.rare
            end
        end
        iconbg = "tankAdventure_propBg_Q"..quality..".png"

		-- 技能描述
		local skillCfg = tankAdventureVoApi:getSkillCfg(tonumber(skillId))
		if skillCfg then
			desc = getlocal("tankAdventure_propertyLb_skill_r"..skillCfg.rangetype,{tankAdventureVoApi:getSkillPropertyPreView(tonumber(skillId), 2)*100,skillCfg.duringtime})
		end
	elseif pType == "g" then
		local keyTb = string.split(key,"_")
        if keyTb and keyTb[1] == "lot" then
            local TACfg = tankAdventureVoApi:getCfg()
            if keyTb[2] == "1" then
                local equipCfg = TACfg.equiplist[1]
                for k,v in pairs(TACfg.equiplist) do
                    if v.id == tonumber(RemoveFirstChar(keyTb[3])) then
                        equipCfg = v
                    end
                end

                pic =  "tankAdventure_equip_"..equipCfg.icon..".png" 
                local nameKey =  "tankAdventure_equipName_"..equipCfg.sx
                name = getlocal(nameKey)..getlocal("tankAdventure_quality_"..equipCfg.ra)
                desc = nameKey
                local quality = equipCfg.ra or 1
                iconbg = "tankAdventure_propBg_Q"..quality..".png"
            elseif keyTb[2] == "2" then
                pic =  "tankAdventure_skillIcon_"..RemoveFirstChar(keyTb[3])..".png" 
                local nameKey =  "tankAdventure_skillName_" .. RemoveFirstChar(keyTb[3])
                name = getlocal(nameKey)
                desc = nameKey
                local quality = 1
                for k,v in pairs(TACfg.skillslist) do
                    if v.id == tonumber(RemoveFirstChar(keyTb[3])) then
                        quality = v.rare
                    end
                end
                iconbg = "tankAdventure_propBg_Q"..quality..".png"
            elseif keyTb[2] == "3" then
                local petCfg = TACfg.petslist[1]
                for k,v in pairs(TACfg.petslist) do
                    if v.id == tonumber(RemoveFirstChar(keyTb[3])) then
                        petCfg = v
                    end
                end

                pic =  "subTank"..RemoveFirstChar(keyTb[3])..".png" 
                local nameKey =  "tankAdventure_petName_"..RemoveFirstChar(keyTb[3])
                name = getlocal(nameKey)
                desc = nameKey
                local quality = petCfg.ra or 1
                iconbg = "tankAdventure_propBg_Q"..quality..".png"
            elseif keyTb[2] == "4" then
                pic = "tankAdventure_sa_"..keyTb[3]..".png" 
                name = getlocal("tankAdventure_Lb47")
                desc = nil
                local quality = 2
                iconbg = "tankAdventure_propBg_Q"..quality..".png"
            end
        else
            pic =  "tankAdventure_item_"..key..".png" 
            local nameKey =  "tankAdventure_itemName_" .. key
            name = getlocal(nameKey)
            desc = "tankAdventure_itemDesc_" .. key
			iconbg = "iconBg_blue.png"
        end
    elseif pType == "pdn" or pType == "pn" then		--舰队编制
		name = getlocal("poseidon_"..key .. "_name")
		desc = "poseidon_" ..key .. "_desc"
		pic = "poseidon_"..key.."_icon.png"
		iconbg = "iconBg_orange.png"
	elseif G_formatPropUseCommon[pType] == 1 then -- 注意！！这个作为最后一条，新增的在这行上面加!!!!!!!!!!!!!!!!
        name = getlocal("commonPropName_"..pType.."_"..key)
        desc = "commonPropDesc_"..pType.."_"..key
        pic = "commonPropIcon_"..pType.."_"..key..".png"
        iconbg = "iconBg_blue.png"
        if pType == "shcj" then
            iconbg = "iconBg_purple.png"
		elseif pType == "hdsg" then
			local vo = activityVoApi:getActivityVo("hdsg")
			if vo and activityVoApi:isStart(vo) and vo.version == 2 then
				if key == "p3" then
					pic = "commonPropIcon_"..pType.."_"..key.."_v"..vo.version..".png"
					name = getlocal("commonPropName_"..pType.."_"..key.."_v"..vo.version)
					desc = "commonPropDesc_"..pType.."_"..key.."_v"..vo.version
				elseif key == "p5" or key == "p6" then
					desc = "commonPropDesc_"..pType.."_"..key.."_v"..vo.version
				end
			end
		elseif pType == "qmngy" and key == "b5" or key == "b999" then
			local ver
			if acQmngyVoApi and acQmngyVoApi.getVersion then
				ver = tonumber(acQmngyVoApi:getVersion())
			end
			if ver == nil then
				local vo = activityVoApi:getActivityVo("qmngy")
				if vo and vo.version then
					ver = tonumber(vo.version)
				end
			end
			if ver == 2 or ver == 3 then
				local nameKey = "commonPropName_"..pType.."_"..key.."_v"..ver
				local nameValue = getlocal(nameKey)
				if nameValue ~= nameKey then
					name = nameValue
				end
				local descKey = "commonPropDesc_"..pType.."_"..key.."_v"..ver
				if getlocal(descKey) ~= descKey then
					desc = descKey
				end
				if key == "b5" then
					pic = "commonPropIcon_"..pType.."_"..key.."_v"..ver..".png"
				end
			end
		elseif pType == "ylc" then
            pic = "ac_"..pType.."_"..key..".png"
            if key == "p2" then
                iconbg = "iconBg_orange.png"
            end
            if key == "p3" then
                iconbg = "iconBg_purple.png"
            end
        elseif pType == "xwlk" then
            iconbg = "iconBg_orange.png"
        elseif pType == "xycg" then
            iconbg = "iconBg_orange.png"
        elseif pType == "xzzz" and (key == "r1" or key == "r2" or key == "r3") then
            pic = "ac_xzzz_btnAdd.png"
		elseif pType == "xrzz" and (key == "r1" or key == "r2" or key == "r3" or key == "r4") then
            pic = "ac_xzzz_btnAdd.png"
		elseif pType == "jtyf" and key == "p1" then
			iconbg = "iconBg_orange.png"
        elseif pType == "zjbp" then
            iconbg = "iconBg_gray.png"
            pic = "commonPropIcon_"..pType.."_"..key..".png"
        elseif pType == "etjtb" then
            iconbg = "iconBg_orange.png"
            pic = "commonPropIcon_"..pType.."_"..key..".png"
            local s = string.sub(key,2)
            if tonumber(s) > 200 then    --探照灯类型
                name = getlocal("ac_etjtb_tzd_name",{ tonumber(s) - 200})
                desc = getlocal("ac_etjtb_tzd_name",{ tonumber(s) - 200})
            end
        elseif pType == "jjjg" and key == "j1" then
            iconbg = "iconBg_purple.png"
        elseif pType == "jsct" then
            if key == "p1" then
                iconbg = "iconBg_orange.png"
            elseif key == "p2" then
                iconbg = "iconBg_purple.png"
            end
        elseif pType == "jhzz" then
            iconbg = "iconBg_purple.png"
		elseif pType == "xplr" then
			if key == "p1" then
                iconbg = "iconBg_purple.png"
            else
                if key == "pr2" or key == "pr3" and acXplrVoApi then
                    local priIndex = tonumber(string.sub(key, 3, 3))
                    local priCfg = acXplrVoApi:getAcCfg("privilegeList")[priIndex]
                    local descParam = key == "pr2" and {priCfg.value[1], priCfg.value[2]*100} or {priCfg.value[1]*100}
                    desc = getlocal("commonPropDesc_"..pType.."_"..key, descParam)
                end
            end
        elseif pType == "tycj" then
            local vo = acTycjVoApi:getAcVo()
            if vo and vo.appear >= 2 then
                name = getlocal("commonPropName_tycj_v"..vo.appear.."_"..key)
                desc = "commonPropDesc_tycj_v"..vo.appear.."_"..key
                pic = "commonPropIcon_tycj_v"..vo.appear.."_"..key..".png"
            end
        elseif pType == "crazytank" then
            local arr = {"iconBg_blue.png","iconBg_gray.png","iconBg_green.png","iconBg_purple.png","iconBg_blue.png","iconBg_orange.png","iconBg_gray.png"}
            local idx = string.sub(key,2)
            if arr[tonumber(idx)] then
                iconbg = arr[tonumber(idx)]
            end
			--钻头、炸弹的道具图标底色改为橙色
			if idx == "35" or idx == "36" then
				iconbg = "iconBg_orange.png"
			end
        end
	elseif otherPTypeTb[pType] == 1 then
		name = getlocal("other_pName_"..pType.."_"..key)
		desc = getlocal("other_pDesc_"..pType.."_"..key)
		if pType == "dxwj" and (key == "b1" or key == "b2") then
			name = getlocal("other_pName_"..pType.."_box")
			desc = getlocal("other_pDesc_"..pType.."_box")
		end
		pic = "other_pIcon_"..pType.."_"..key..".png"
		if pType == "ylbd" and acYlbdVoApi then
			local vo = acYlbdVoApi:getAcVo()
			if vo and vo.appear and vo.appear > 1 and key == "a3" then
				pic = "other_pIcon_ylbd_a3_v"..(vo.appear)..".png"
			end
		end
		local bgCfg = {
			pfzm={box1="iconBg_purple.png", box2="iconBg_blue.png", box3="iconBg_green.png"},
			ylbd={a1="iconBg_purple.png", a2="iconBg_purple.png", a3="iconBg_blue.png"},
			dxwj={b1="iconBg_purple.png", b2="iconBg_orange.png"},
			xyc={a1="iconBg_blue.png", a2="iconBg_orange.png", a3="iconBg_orange.png", a4="iconBg_purple.png", a5="iconBg_purple.png", a6="iconBg_purple.png", a7="iconBg_blue.png", a8="iconBg_blue.png", a9="iconBg_green.png", a10="iconBg_green.png"},
			shiparc={a1="iconBg_orange.png", a2="iconBg_purple.png", a3="iconBg_green.png"},
			slht={p2="iconBg_orange.png"},
		}
		iconbg = "iconBg_blue.png"
		if bgCfg[pType] and bgCfg[pType][key] then
			iconbg = bgCfg[pType][key]
		end
		if pType == "spy" then
			iconbg = spyVoApi:getPropIconBgPic(key)
		end
		if pType == "tzjh" and (key == "b1" or key == "b2" or key == "b3" or key == "b4") then
			name = getlocal("ac_tzjh_boxTitle"..(string.sub(key, 2, 2)))
		end
	elseif pType == "drt" then
		id = tonumber(RemoveFirstChar(key))
		eType = string.sub(key,1,1)
		if eType == "w" then
			name = getlocal("dockRefit_weaponName_"..key)
			desc = "email_zanwu"
			pic = "dockRefit_weaponIcon_"..key..".png"
			local cfg = dockRefitVoApi:getCfg("weaponList")[key]
			iconbg = G_iconBkg_new_tb[cfg.quality]
		elseif eType == "f" then
			name = getlocal("dockRefit_fragmentName",{getlocal("dockRefit_weaponName_w"..id)})
			desc = getlocal("dockRefit_fragmentDesc",{getlocal("dockRefit_weaponName_w"..id)})
			pic = "dockRefit_weaponIcon_w"..id..".png"
			local cfg = dockRefitVoApi:getCfg("fragList")[key]
			iconbg = G_iconBkg_new_tb[cfg.quality]
			mpic="newUI_suiPian.png"
		else
			name = getlocal("dockRefit_propName_"..key)
			desc = "dockRefit_propDesc_"..key
			pic = "dockRefit_propIcon_"..key..".png"
			local cfg = dockRefitVoApi:getCfg("propList")[key]
			iconbg = G_iconBkg_new_tb[cfg.quality]
		end
	elseif pType == "fsjnl" then
		name = getlocal("acFsjnl_propName_" .. key)
		desc = "acFsjnl_propDesc_" .. key
		pic = "acFsjnl_icon_"..key..".png"
		iconbg = "iconBg_blue.png"
	elseif pType == "jhsz" then
		name = getlocal("acJhsz_propName_" .. key)
		desc = "acJhsz_propDesc_" .. key
		pic = "acJhsz_icon_"..key..".png"
		iconbg = "iconBg_blue.png"
	elseif pType == "lmzj" then
		name = getlocal("acLmzj_item_name_" .. key)
		desc = "acLmzj_item_desc_" .. key
		pic = "acLmzj_item_icon_"..key..".png"
		iconbg = "iconBg_blue.png"
	elseif pType == "mmpy" then
		name = getlocal("ac_mmpy_"..key .. "_name")
        desc = "ac_mmpy_" ..key .. "_desc"
        pic = "ac_mmpy_"..key.."_icon.png"
        iconbg = "equipBg_orange.png"
	elseif pType == "cssx" then
		name = getlocal("ac_cssx_propName_" .. key)
		desc = "ac_cssx_propDesc_" .. key
		pic = "acCssx_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "xrzz"then
		name = getlocal("ac_xrzz_"..key .. "_name")
		desc = "ac_xrzz_" ..key .. "_desc"
		pic = "ac_xrzz_"..key.."_icon.png"
		iconbg = "equipBg_orange.png"
	elseif pType == "fyjh" then
		name = getlocal("ac_fyjh_propName_" .. key)
		desc = "ac_fyjh_propDesc_" .. key
		pic = "acFyjh_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "relic" then
		eType = string.sub(key,1,1)
		id = tonumber(RemoveFirstChar(key))
		if eType == "f" then
			desc = "relic_fragmentDesc"
			local relicKey = relicVoApi:getRelicKeyOfFragment(key)
			iconbg = relicVoApi:getRelicIconBgPic(relicKey)
			descParam = {getlocal("relic_name_" .. relicKey)}
			pic = relicVoApi:getRelicIconPic(relicKey)
			name = getlocal("relic_name_fragment",{getlocal("relic_name_" .. relicKey)})
		elseif eType == "p" then
			pic = relicVoApi:getRelicIconPic(key)
			name = getlocal("relic_name_" .. key)
			desc = "relic_commonDesc"
			descParam = {getlocal("relic_name_" .. key)}
			iconbg = relicVoApi:getRelicIconBgPic(key)
		elseif eType == "r" then
			pic = relicVoApi:getRelicIconPic(key)
			name = getlocal("relic_name_" .. key)
			desc = "relic_desc_" .. key
			iconbg = "iconBg_blue.png"
		end
	elseif pType == "midautumn" then
		name = getlocal("ac_midautumn_propName_" .. key)
		desc = "ac_midautumn_propDesc_" .. key
		pic = "acmidautumn_"..key.."_icon.png"
		iconbg = "iconBg_blue.png"
	elseif pType == "zjdmx" then
		name = getlocal("zjdmx_name_"..key)
        desc = "zjdmx_desc_" ..key
        pic = "zjdmx_item_"..key..".png"
        iconbg = "iconBg_blue.png"
	elseif pType == "wld" then -- 战地孤岛 warLand
		eType = string.sub(key,1,1) 
		name = getlocal("warLand_propName_"..key)
        desc = "warLand_propDesc_" ..key
		pic = "warLand_propIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
		if G_checkIsSameString(eType, "b") == true then
			name = warLandVoApi:getBuildNameStr(key)
			desc = "warLand_buildDesc_common"
			iconbg = warLandVoApi:getBuildIconBgPic(key)
		end
	end
	return name,pic,desc,id,index,eType,equipId,iconbg,mpic,descParam
end

function G_isAsia(slLan)--判断是否为亚洲文字（一般情况下，文字适配亚洲文字为一种情况，其他国家文字为一种情况）
    local curLan = G_getCurChoseLanguage()
    if slLan then
        if curLan == slLan then
            return true
        end
    elseif curLan == "cn" or curLan == "tw" or curLan == "ja" or curLan == "ko" then
        return true
    end
    return false
end

-- 抽奖记录
function G_showRewardLog(layerNum, report, costItem, titleStr)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRewardLogSD"
	local td = acJjjgRewardLogSD:new(report, costItem)
	local titleStr = titleStr or getlocal("activity_customLottery_RewardRecode")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 600, noTouch=true}
	td:init(params)
end

--标题 + 背景色
function G_createNewTitle(title, size, flag, isNeedHeght, fontType)
    local titleStr = title[1] or ""
    local fontSize = title[2] or 28
    local color = title[3] or G_ColorWhite
    local titleBg = CCSprite:createWithSpriteFrameName("sc_title_xs.png")
    titleBg:setAnchorPoint(ccp(0.5, 0))
    local scaleX = size.width / titleBg:getContentSize().width
    titleBg:setScaleX(1)
    
    local fontType = fontType or "Helvetica"
    local titleLb = GetTTFLabelWrap(titleStr, fontSize, CCSizeMake(size.width - 60, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, fontType)
    titleLb:setScaleX(1)
    titleLb:setPosition(titleBg:getContentSize().width / 2, titleLb:getContentSize().height / 2)
    titleLb:setColor(color)
    titleBg:addChild(titleLb)
    
    if flag == nil then
        flag = true
    end
	flag = false
    if flag then
        for i = 1, 2 do
            local pointSp = CCSprite:createWithSpriteFrameName("newPointRect.png")
            pointSp:setPosition(20 + (i - 1) * (titleBg:getContentSize().width - 40), titleLb:getPositionY())
            pointSp:setScaleX(1 / scaleX)
            titleBg:addChild(pointSp)
            
            local pointLineSp = CCSprite:createWithSpriteFrameName("newPointLine.png")
            local angle, posX = 0, 20 + pointLineSp:getContentSize().width / 2
            if i == 1 then
                angle, posX = 180, -posX + 8
            end
            pointLineSp:setPosition(posX, pointSp:getContentSize().height / 2)
            pointLineSp:setRotation(angle)
            pointSp:addChild(pointLineSp)
        end
    end
    local titleHeight = nil
    if isNeedHeght then
        titleHeight = titleLb:getContentSize().height
    end
    return titleBg, titleLb, titleHeight
end

function G_LabelTableViewNew(size, content, fontSize, alignment, color, hspace, rich, realSizeFlag)
    local kCCTextAlignment = alignment or kCCTextAlignmentLeft
    local fontSize = fontSize or 22
    local fontColor = color or G_ColorWhite
    local richFlag = rich or false
    local hspace = hspace or 0
    local cellHeight = 0
    if content and type(content) == "table" then
        for k, v in pairs(content) do
            local str, color, fs, richFlag = v[1], (v[2] or fontColor), (v[3] or fontSize), (v[4] or richFlag)
            if richFlag == true then
                local descLb, lbheight = G_getRichTextLabel(str, {}, fs, size.width, kCCTextAlignment, kCCVerticalTextAlignmentCenter, hspace)
                cellHeight = cellHeight + lbheight
                if k > 1 then
                    cellHeight = cellHeight + hspace
                end
            else
                local descLb = GetTTFLabelWrap(str, fs, CCSizeMake(size.width, 0), kCCTextAlignment, kCCVerticalTextAlignmentCenter)
                cellHeight = cellHeight + descLb:getContentSize().height
                if k > 1 then
                    cellHeight = cellHeight + hspace
                end
            end
        end
    else
        if richFlag == true then
            local descLb, lbheight = G_getRichTextLabel(content, {}, fontSize, size.width, kCCTextAlignment, kCCVerticalTextAlignmentCenter, hspace)
            cellHeight = cellHeight + lbheight
        else
            local descLb = GetTTFLabelWrap(content, fontSize, CCSizeMake(size.width, 0), kCCTextAlignment, kCCVerticalTextAlignmentCenter)
            cellHeight = cellHeight + descLb:getContentSize().height
        end
    end
    
    local function eventHandler(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            local tmpSize = CCSizeMake(size.width, cellHeight)
            return tmpSize
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            local lbPosx, lbPosy = 0, cellHeight
            if content and type(content) == "table" then
                for k, v in pairs(content) do
                    local str, color, fs, richFlag = v[1], (v[2] or fontColor), (v[3] or fontSize), (v[4] or richFlag)
                    if richFlag == true then
                        lbPosx = 0
                        local colorTb = {}
                        if type(color) ~= "table" then
                            colorTb = {color}
                        else
                            colorTb = color
                        end
                        local descLb, lbheight = G_getRichTextLabel(str, colorTb, fs, size.width, kCCTextAlignment, kCCVerticalTextAlignmentCenter, hspace)
                        descLb:setAnchorPoint(ccp(0, 1))
                        descLb:setPosition(lbPosx, lbPosy)
                        cell:addChild(descLb)
                        lbPosy = lbPosy - lbheight
                    else
                        local anchor = ccp(0, 0.5)
                        if kCCTextAlignment == kCCTextAlignmentCenter then
                            lbPosx = size.width / 2
                            anchor = ccp(0.5, 0.5)
                        end
                        local descLb = GetTTFLabelWrap(str, fs, CCSizeMake(size.width, 0), kCCTextAlignment, kCCVerticalTextAlignmentCenter)
                        descLb:setAnchorPoint(anchor)
                        descLb:setPosition(lbPosx, lbPosy - descLb:getContentSize().height / 2)
                        descLb:setColor(color)
                        cell:addChild(descLb)
                        lbPosy = lbPosy - descLb:getContentSize().height - hspace
                    end
                end
            else
                if richFlag == true then
                    local colorTb = {}
                    if type(fontColor) ~= "table" then
                        colorTb = {fontColor}
                    else
                        colorTb = fontColor
                    end
                    local descLb, lbheight = G_getRichTextLabel(content, colorTb, fontSize, size.width, kCCTextAlignment, kCCVerticalTextAlignmentCenter, hspace)
                    descLb:setAnchorPoint(ccp(0, 1))
                    -- descLb:setPosition(lbPosx, lbPosy + lbheight / 2)
                    descLb:setPosition(lbPosx, lbPosy)
                    cell:addChild(descLb)
                else
                    local anchor = ccp(0, 0.5)
                    if kCCTextAlignment == kCCTextAlignmentCenter then
                        lbPosx = size.width / 2
                        anchor = ccp(0.5, 0.5)
                    end
                    local descLb = GetTTFLabelWrap(content, fontSize, CCSizeMake(size.width, 0), kCCTextAlignment, kCCVerticalTextAlignmentCenter)
                    descLb:setAnchorPoint(anchor)
                    descLb:setPosition(lbPosx, lbPosy - descLb:getContentSize().height / 2)
                    descLb:setColor(fontColor)
                    cell:addChild(descLb)
                end
            end
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    
    local tvHeight = size.height
    if realSizeFlag == true then
        if cellHeight < tvHeight then
            tvHeight = cellHeight
        end
    end
    local function callBack(...)
        return eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    local tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(size.width, tvHeight), nil)
    return tv, cellHeight, tvHeight
end

--格式化阿拉伯数字
--@digit : 0-10的数字
function G_formatArabicDigit(digit)
    local digitTb = {"Ⅰ", "Ⅱ", "Ⅲ", "Ⅳ", "Ⅴ", "Ⅵ", "Ⅶ", "Ⅷ", "Ⅸ", "Ⅹ"}
    return (digitTb[digit] or digit)
end

function G_addResource8888(callback)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    
    if callback then
        callback()
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
end

--3k 是否显示青少年模式按钮
function G_get3kYoungBtnStr()
	deviceHelper:luaPrint("G_get3kYoungBtnStr...")
	if (G_curPlatName()=="9002002" and G_Version>=59) or (G_curPlatName()=="9001001" and G_Version>=35) or (string.sub(G_curPlatName(), 1, 4) == "9003" and G_Version>=51) or G_curPlatName()=="0" or G_curPlatName()=="9001007" then
	    local tmpTb={}
	    tmpTb["action"]="customAction"
	    tmpTb["parms"]={}
	    tmpTb["parms"]["type"]="callbacKKKTeenagerModeName"
	    local cjson=G_Json.encode(tmpTb)
	    return G_accessCPlusFunction(cjson)
    else
    	return ""
    end
end

--3k 点击打开青少年模式
function G_open3kYoungMode()
	deviceHelper:luaPrint("G_open3kYoungMode...")
    local tmpTb={}
    tmpTb["action"]="customAction"
    tmpTb["parms"]={}
    tmpTb["parms"]["type"]="openTeenagerSetting"
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

--重新返回登录页面
--pullServerCfgFlag：重新登录是否需要重新拉取最新服务器列表
--tip：该方法与设置页面切换账号不同，此方法只是简单的回到登录页面，不做具体平台切换账号处理
function G_backToLoginScene(pullServerCfgFlag)
    if pullServerCfgFlag == true then
        G_getServerCfgFromHttp(true) --拉取最新服务器列表
    end
    base:changeServer()
end

-- 德国安卓 是否显示删除账号按钮
function G_checkShowMovgaDeleteUserBtn()
	if (G_curPlatName()=="9005002" and G_Version>=36) then
	    local tmpTb={}
	    tmpTb["action"]="customAction"
	    tmpTb["parms"]={}
	    tmpTb["parms"]["type"]="callbacMovgaShowDeleteUser"
	    local cjson=G_Json.encode(tmpTb)
	    return G_accessCPlusFunction(cjson)
    else
    	return ""
    end
end

function G_DelayTime(node,callBack,time)
    local time = time or 0.5
    local delay=CCDelayTime:create(time)
    local callFunc=CCCallFuncN:create(callBack)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    local seq1=CCSequence:create(acArr)
    node:runAction(seq1)
end

function G_addBlackLayer(parent, opcity)
    local clayer = CCLayerColor:create(ccc4(0, 0, 0, opcity))
	clayer:setContentSize(parent:getContentSize())
    parent:addChild(clayer)
    clayer:setPosition(0, 0)
    return clayer
end

function G_table_remove(tab, value)
    for _, v in pairs(tab) do
        if v == value then 
            table.remove(tab,_)
        end
    end
    return tab
end


--x轴下 取两点之间的角度
function G_getAngle(clockwise, p1, p2)--clockwise :顺时针 p1:起始坐标，p2:终点坐标
    if clockwise then
        local angle = math.atan2((p2.y - p1.y), (p2.x - p1.x))--弧度
        local theta = angle * (180 / math.pi)--角度 math.pi:圆周率
        return theta
    else
        local angle = math.atan2((p1.y - p2.y), (p2.x - p1.x))--弧度
        local theta = angle * (180 / math.pi)--角度 math.pi:圆周率
        return theta
    end
end

--3k 是否已经绑定3k官方账号（鸿蒙包）
-- 返回值为字符串：如果非空字符，则显示按钮，并且以返回内容为按钮名称
function G_checkIsBindFor3k()
	deviceHelper:luaPrint("checkIsBindFor3k...")
    local tmpTb={}
    tmpTb["action"]="customAction"
    tmpTb["parms"]={}
    tmpTb["parms"]["type"]="checkIsBindFor3k"
    local cjson=G_Json.encode(tmpTb)
    return G_accessCPlusFunction(cjson)
end

-- 是否显示 3kwan包模式勾选按钮
function G_checkShow3kModeBtn()
	-- 鸿蒙ohos包显示
	if G_curPlatName() == "9003001" and G_getchannelID() == "271" then
		return true
	elseif G_curPlatName() == "9001007" then -- 3kwan的鸿蒙子渠道
		return true
	end
	return false
end

-- 设置3kwan包模式开关
function G_set3kModeSwitch(flag)
	if G_checkShow3kModeBtn() == false then
		do return end
	end
	G_kkkModeToSDK(flag)
	CCUserDefault:sharedUserDefault():setStringForKey("ohosTo3kModeSwitch", flag == true and "1" or "0")
	CCUserDefault:sharedUserDefault():flush()
end

-- 获取3kwan包模式开关
function G_get3kModeSwitch()
	if G_checkShow3kModeBtn() == false then
		do return false end
	end
	local str = CCUserDefault:sharedUserDefault():getStringForKey("ohosTo3kModeSwitch")
	if str == "1" then
		return true
	end
	return false
end

-- 通知sdk，更改3kwan包模式开关
function G_kkkModeToSDK(flag)
	if G_checkShow3kModeBtn() == false then
		do return end
	end
	local tmpTb={}
	tmpTb["action"]="customAction"
	tmpTb["parms"]={}
	tmpTb["parms"]["type"]= flag == true and "ohosTokkkFlag" or "kkkToOhosFlag"
	local cjson=G_Json.encode(tmpTb)
	G_accessCPlusFunction(cjson)
end

function G_clearServerCfg()
	if G_checkShow3kModeBtn() == false then
		do return end
	end
	base.getSvrConfigFromHttpSuccess = false
	base.getSvrConfigFromHttpForMixSuccess = false
	package.loaded["luascript/script/config/serverconfig/serverCfg"] = nil
	require "luascript/script/config/serverconfig/serverCfg"
end

-- 显示增加能量的动画
-- showCenter：是否显示在屏幕中间
function G_showAddEnergyAciton(addNum,layerNum,showCenter)
	local name,pic,desc,id,index,eType,equipId,bgname = getItem("energy","u")
	local award={type="u",key="energy",pic=pic,name=name,num=addNum,desc=desc,id=id,iconbg=bgname}
	local reward={award}
	require "luascript/script/game/scene/gamedialog/newTipSmallDialog"
	newTipSmallDialog:showNewTipsDialog(reward,layerNum,showCenter)
end

-- 将一个数字字符串，转成table
function G_getNumTb(numStr)
	local num = tonumber(numStr)
	local len = #numStr
	local numTb = {}
	for i=1,len do
		local num2 = math.floor((num/math.pow(10,i)*10)%10)
		table.insert(numTb, 1, num2)
	end
	return numTb
end

-- 根据配置获取对应充值档位
-- zg={CN={11,268},GEM={2,305},USA={2,300}},
function G_getPayIdxByCfg(payCfg)
	local payIdx = nil
	local vipNum = nil
	if G_isGermony() and payCfg.GEM then
        payIdx = payCfg.GEM[1]
        vipNum = payCfg.GEM[2]
    elseif G_checkPlatIsUs()==true and payCfg.USA then
    	payIdx = payCfg.USA[1]
        vipNum = payCfg.USA[2]
    elseif payCfg.CN then
    	payIdx = payCfg.CN[1]
        vipNum = payCfg.CN[2]
    end
    return payIdx, vipNum
end

function G_setCache2(key,str)
	local cacheStr="a"..playerVoApi:getUid()..key
	CCUserDefault:sharedUserDefault():setStringForKey(cacheStr,str)
    CCUserDefault:sharedUserDefault():flush()
end

function G_getCache2(key)
	local cacheStr="a"..playerVoApi:getUid()..key
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheStr)
	return str
end

--node:父容器 point:坐标 tagPro:proGress tag值  tagLabel: label tag值 labelText:显示的文字 spriteNameBg:背景图帧名 spriteNamePro:前景图帧名 tagBg:背景图tag
-- changeRage 图片是横向还是纵向拉升（0，1）纵向 （1,0）横向
function AddProgramTimer2(node, point, tagPro, tagLabel, labelText, spriteNameBg, spriteNamePro, tagBg, scaleX, scaleY, barOpacity, changeRage, labelSize, barPos, zOrder, newMidPoint,bgzOrder)
    local psSprite1 = CCSprite:createWithSpriteFrameName(spriteNamePro);
    if barOpacity then
        psSprite1:setOpacity(barOpacity)
    end
    if changeRage == nil then
        changeRage = ccp(1, 0)
    end
    local timerSprite = CCProgressTimer:create(psSprite1);
    timerSprite:setMidpoint(newMidPoint or ccp(0, 1));
    timerSprite:setBarChangeRate(changeRage);
    timerSprite:setType(kCCProgressTimerTypeBar);
    timerSprite:setTag(tagPro);
    timerSprite:setPosition(point);
    if barPos then
        timerSprite:setPosition(barPos);
    end
    if scaleX == nil then
        scaleX = 1
    end
    if scaleY == nil then
        scaleY = 1
    end
    timerSprite:setScaleX(scaleX)
    timerSprite:setScaleY(scaleY)
    if zOrder == nil then
        zOrder = 2
    end
    node:addChild(timerSprite, zOrder);
    timerSprite:setPercentage(0); --设置初始百分比的值
    
    if labelSize == nil then
        labelSize = 24
    end
    if labelText ~= nil then
        local label = GetTTFLabel(labelText, labelSize);
        label:setPosition(ccp(timerSprite:getContentSize().width / 2, timerSprite:getContentSize().height / 2));
        timerSprite:addChild(label, 5);
        label:setTag(tagLabel);
    end
    
    if spriteNameBg ~= nil then
        local loadingBk = CCSprite:createWithSpriteFrameName(spriteNameBg);
        loadingBk:setPosition(point);
        loadingBk:setTag(tagBg);
        
        loadingBk:setScaleX(scaleX)
        loadingBk:setScaleY(scaleY)
        node:addChild(loadingBk, bgzOrder or 1);
        
    end
    return timerSprite, psSprite1
end

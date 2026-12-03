killRaceDialog=commonDialog:new()

function killRaceDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mainBg = nil
    nc.refreshListener = nil
    nc.waitShowChangeTb = {} -- 段位变化提示面板的等待队列，当此dialog显示的时候才会开始执行
    nc.keepTick = true

    G_ap("public/killRace/killRaceImage")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/killRace/killRaceEffectImage1.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/killRace/killRaceEffectImage2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

--用户处理特殊需求,没有可以不写此方法
function killRaceDialog:doUserHandler()
	
	self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
	self.panelLineBg:setVisible(false)

	-- 准备期
	if killRaceVoApi:getSeasonStatus()==0 then
		self:initSignUp()
	else
		-- 数据初始化
		local function requestCallBack(giveTb)
			-- 重置需要判断段位是否下降
			killRaceVoApi:setCheckGradeLessFlag(false)
	        -- 已经报过名则显示主页
			if killRaceVoApi:getIsSignUp()==1 then
				self:initMainDialog()
				self:initBottomMenu()
				if giveTb then
		        	self:showTroopGiveDialog(giveTb)
		        end
			else
				self:initSignUp()
			end
	    end
	    -- 打开夺海奇兵面板，重新初始化数据，需要判断段位是否下降
	    killRaceVoApi:setCheckGradeLessFlag(true)
	    killRaceVoApi:requestInitData(requestCallBack)

	    -- 注册事件
	    -- eType: 1.段位变化时，需要显示变化小面板，并刷新主页手。变化小面板会插入显示队列，当此bgLayer显示的时候，才会弹出
	    --        2.战斗结束，无段位变化，刷新主页数据即可
		local function refreshListener(event,data)
	        if data then
	        	if data.eType==1 then
		        	-- 加入等待队列，当此dialog显示的时候执行，此队列长度为1
		        	if self.waitShowChangeTb==nil then
		        		self.waitShowChangeTb = {}
		        	else
		        		-- 队列之前有等待的显示了，则清楚掉，加入最新的
		        		if self.waitShowChangeTb[1]~=nil then
		        			self.waitShowChangeTb = {}
		        		end
		        	end
		        	table.insert(self.waitShowChangeTb,data)
	        	end
	        	if self.bgLayer and self.mainBg then
	        		self:initMainDialog()
	        	end
	        end
	    end
	    self.refreshListener=refreshListener
	    eventDispatcher:addEventListener("killRace.main.refresh",refreshListener)
	end
end

-- 初始化底部按钮
function killRaceDialog:initBottomMenu()
	local function rankHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:goToSubDialogHandler()
	   	killRaceVoApi:showRankDialog(self.layerNum+1,self)
	end
	local rankItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rankHandler,nil,getlocal("mainRank"),G_t8)
	rankItem:setPosition(ccp(G_VisibleSizeWidth/5,65))

	local function recordHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:goToSubDialogHandler()
	   	killRaceVoApi:showRecordDialog(self.layerNum+1,self)
	end
	local recordItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",recordHandler,nil,getlocal("arena_fightRecord"),G_t8)
	recordItem:setPosition(ccp(G_VisibleSizeWidth/2,65))

	local function shopHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:goToSubDialogHandler()
	   	killRaceVoApi:showShopDialog(self.layerNum+1,self)
	end
	local shopItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",shopHandler,nil,getlocal("market"),G_t8)
	shopItem:setPosition(ccp(G_VisibleSizeWidth*4/5,65))

	local menu = CCMenu:createWithItem(rankItem)
	menu:addChild(recordItem)
	menu:addChild(shopItem)
	menu:setPosition(ccp(0,0))
	menu:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(menu,3)
end

-- 初始化报名界面
function killRaceDialog:initSignUp()

	if self.mainBg~=nil then
		-- 先移除自动计时器
		local label = self.mainBg:getChildByTag(101)
		if label then
			label = tolua.cast(self.mainBg:getChildByTag(101),"CCLabelTTF")
			if label then
				label:stopAllActions()
				label:removeFromParentAndCleanup(true)
				label = nil
			end
		end
		self.mainBg:removeFromParentAndCleanup(true)
		self.mainBg = nil
	end
	self.mainBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
	self.mainBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-82))
	self.mainBg:setAnchorPoint(ccp(0,0))
	self.mainBg:setPosition(ccp(0,0))
	self.mainBg:setOpacity(0)
	self.bgLayer:addChild(self.mainBg,2)

	local width = self.mainBg:getContentSize().width
	local height = self.mainBg:getContentSize().height

	local bgSp = CCSprite:create("public/killRace/killRaceSignBg.jpg")
	bgSp:setAnchorPoint(ccp(0.5,1))
	bgSp:setPosition(ccp(width/2,height-69))
	self.mainBg:addChild(bgSp)

	self.panelLineBg:setVisible(true)
	self.panelLineBg:setContentSize(CCSizeMake(bgSp:getContentSize().width+2,bgSp:getContentSize().height+62))
	self.panelLineBg:setAnchorPoint(ccp(0.5,1))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90))

	local fontSize = 25
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
	end

	-- 开赛时间
	local warTime = GetTTFLabelWrap(getlocal("killRace_war_time",{G_getDateStr(killRaceVoApi:getSeasonStartTime(),true,true),G_getDateStr(killRaceVoApi:getSeasonEndTime(),true,true)}),G_t11,CCSizeMake(G_VisibleSizeWidth-40-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	warTime:setAnchorPoint(ccp(0,0.5))
	warTime:setPosition(ccp(30,height-40))
	self.mainBg:addChild(warTime)

	-- 竞技简单介绍
	local descBg =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(20,20,10,10),function()end)
	descBg:setContentSize(CCSizeMake(bgSp:getContentSize().width,self.mainBg:getContentSize().height-self.panelLineBg:getContentSize().height-136))
	descBg:ignoreAnchorPointForPosition(false)
	descBg:setAnchorPoint(ccp(0.5,0))
	descBg:setPosition(ccp(width/2,125))
	self.mainBg:addChild(descBg)

	local descLb = G_LabelTableView(CCSizeMake(descBg:getContentSize().width-120,descBg:getContentSize().height-90),getlocal("killRace_sign_play_desc"),fontSize,kCCTextAlignmentLeft,G_ColorServerLocalBlue)
    descLb:setAnchorPoint(ccp(0,0))
    descLb:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    descLb:setPosition(ccp(60,20))
    descBg:addChild(descLb)

    -- 状态倒计时背景
    local cdTimeBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    cdTimeBg:setAnchorPoint(ccp(0.5,1))
    cdTimeBg:setPosition(ccp(descBg:getPositionX(),descBg:getPositionY()+descBg:getContentSize().height-2))
    self.mainBg:addChild(cdTimeBg)

   	local function checkSeasonCfg()
   		-- 计算赛季
	    killRaceVoApi:computeSeason()
	    -- 读取赛季配置
	    killRaceVoApi:loadSeasonConfig()
   	end
   	checkSeasonCfg()

    -- 状态与倒计时
    local matchStatus,cdTime = killRaceVoApi:getSeasonStatus()
    -- 倒计时
	local cdTimeLb = GetTTFLabelWrap(getlocal("killRace_match_status_"..matchStatus).."："..GetTimeForItemStrState(cdTime),G_t15,CCSizeMake(G_VisibleSizeWidth-40-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	cdTimeLb:setAnchorPoint(ccp(0.5,0.5))
	cdTimeLb:setPosition(ccp(cdTimeBg:getPositionX(),cdTimeBg:getPositionY()-cdTimeBg:getContentSize().height/2))
	cdTimeLb:setTag(101)
	self.mainBg:addChild(cdTimeLb)

	local function goTimeHandler()
		if self.mainBg then
			local label = self.mainBg:getChildByTag(101)
			if label then
				label = tolua.cast(self.mainBg:getChildByTag(101),"CCLabelTTF")
				if label then
					cdTime = cdTime - 1
					if cdTime<=0 then
						local status,cdTimeNew = killRaceVoApi:getSeasonStatus()
						matchStatus = status
						cdTime = cdTimeNew
					end
					label:setString(getlocal("killRace_match_status_"..matchStatus).."："..GetTimeForItemStrState(cdTime))
				end
			end
		end
	end
	local goTimeDelay = CCDelayTime:create(1)
	local goTimeFunc = CCCallFunc:create(goTimeHandler)
	local goTimeSeq = CCSequence:createWithTwoActions(goTimeDelay,goTimeFunc)
	local goTimeRep = CCRepeatForever:create(goTimeSeq)
	cdTimeLb:runAction(goTimeRep)

	local function signUpHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 战斗期才可以报名
        if killRaceVoApi:getSeason()>0 and killRaceVoApi:getSeasonStatus()==1 then
	        local function requestCallBack()
	        	local function initCallBack(giveTb)
	    			self:initMainDialog()
	    			self:initBottomMenu()
			        local function confirmHandler()
			        	if giveTb then
				        	self:showTroopGiveDialog(giveTb)
				        end
					end
					killRaceVoApi:showKillRaceSignSuccess(self.layerNum+1,confirmHandler)
	    		end
				killRaceVoApi:requestInitData(initCallBack)
	        end
	        killRaceVoApi:requestSignUp(requestCallBack)
	    else
	    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_sign_stauts_prompt"),28)
	    end
	end
	local signUpItem = GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",signUpHandler,nil,getlocal("allianceWar_sign"),fontSize)
	signUpItem:setPosition(ccp(width/2,65))

	local function infoHandler()
	   	local td=smallDialog:new()
        local str1 = getlocal("killRace_sign_info_1")
        local str2 = getlocal("killRace_sign_info_2",{killRaceCfg.levelLimit})
        local str3 = getlocal("killRace_sign_info_3",{killRaceCfg.season,killRaceCfg.offSeason})
        local str4 = getlocal("killRace_sign_info_4")
        local str5 = getlocal("killRace_sign_info_5")
        local tabStr = {" ",str5,str4,str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler,11)
	infoItem:setScale(0.9)
	infoItem:setPosition(ccp(width-75,warTime:getPositionY()))

	local menu = CCMenu:createWithItem(infoItem)
	menu:addChild(signUpItem)
	menu:setPosition(ccp(0,0))
	menu:setTouchPriority(-(self.layerNum-1)*20-2)
	self.mainBg:addChild(menu)
end

-- 初始化主页
function killRaceDialog:initMainDialog()

	if self.mainBg~=nil then
		-- 先移除自动计时器
		local label = self.mainBg:getChildByTag(101)
		if label then
			label = tolua.cast(self.mainBg:getChildByTag(101),"CCLabelTTF")
			if label then
				label:stopAllActions()
				label:removeFromParentAndCleanup(true)
				label = nil
			end
		end
		self.mainBg:removeFromParentAndCleanup(true)
		self.mainBg = nil
	end
	self.mainBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
	self.mainBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-82))
	self.mainBg:setAnchorPoint(ccp(0,0))
	self.mainBg:setPosition(ccp(0,0))
	self.mainBg:setOpacity(0)
	self.bgLayer:addChild(self.mainBg,2)

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bgSp = CCSprite:create("public/killRace/killRaceHomeBg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	bgSp:setAnchorPoint(ccp(0.5,1))
	bgSp:setPosition(ccp(self.mainBg:getContentSize().width/2,self.mainBg:getContentSize().height-10))
	local bgSpScaleY = 1
	if G_VisibleSizeHeight>1136 then
		bgSpScaleY = 1.3
	elseif G_VisibleSizeHeight==1136 then
		bgSpScaleY = 1.2
	end
	bgSp:setScaleY(bgSpScaleY)
	self.mainBg:addChild(bgSp)

	local width = self.mainBg:getContentSize().width
	local height = self.mainBg:getContentSize().height

	-- 段位介绍
	local function gradeDescHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:goToSubDialogHandler()
        killRaceVoApi:showGradeInfoDialog(self.layerNum+1,self)
	end
	-- 段位图标
	local gradeIconItem = GetButtonItem6("killRace_grade_icon_"..killRaceVoApi:getNowGrade()..".png",gradeDescHandler)
	gradeIconItem:setAnchorPoint(ccp(0.5,0.5))
	gradeIconItem:setPosition(ccp(width/2,height-220*bgSpScaleY))
	if killRaceVoApi:getNowGrade()>1 and killRaceVoApi:getNowGrade()<5 then
		-- 小段位
		local nowQueue = killRaceVoApi:getNowQueue()
		local defaultStar = CCSprite:createWithSpriteFrameName("killRace_star_icon.png")
		local posTb = G_getIconSequencePosx(2,defaultStar:getContentSize().width,gradeIconItem:getContentSize().width/2,nowQueue)
		for k=1,nowQueue,1 do
			local starIcon = CCSprite:createWithSpriteFrameName("killRace_star_icon.png")
			starIcon:setAnchorPoint(ccp(0.5,0.5))
			starIcon:setPosition(ccp(posTb[k],defaultStar:getContentSize().height/2+5))
			gradeIconItem:addChild(starIcon,1)
		end
	end

  	-- 循环的亮晶晶
    local repeatStarParticle = CCParticleSystemQuad:create("public/killRace/killRaceRepeatStar.plist")
    repeatStarParticle:setPositionType(kCCPositionTypeGrouped)
    repeatStarParticle:setPosition(ccp(gradeIconItem:getPositionX(),gradeIconItem:getPositionY()+20))
    repeatStarParticle:setAutoRemoveOnFinish(true) -- 自动移除
    self.mainBg:addChild(repeatStarParticle,7)

    -- local function showLightAction()
    -- 	-- 播放一次的转圈光
	   --  local lightParticle = CCParticleSystemQuad:create("public/killRace/killRaceRepeatLight.plist")
	   --  lightParticle:setPositionType(kCCPositionTypeGrouped)
	   --  lightParticle:setPosition(ccp(gradeIconItem:getPositionX(),gradeIconItem:getPositionY()+10))
	   --  lightParticle:setAutoRemoveOnFinish(true) -- 自动移除
	   --  self.mainBg:addChild(lightParticle,7)
    -- end

    local function showBoomAction()
    	-- 播放一次的爆炸
	    local boomParticle = CCParticleSystemQuad:create("public/killRace/killRaceBoom.plist")
	    if boomParticle then
		    boomParticle:setPositionType(kCCPositionTypeGrouped)
		    boomParticle:setPosition(ccp(gradeIconItem:getPositionX(),gradeIconItem:getPositionY()+15))
		    boomParticle:setAutoRemoveOnFinish(true) -- 自动移除
		    self.mainBg:addChild(boomParticle,7)
		end
    end
    -- local lightDelay = CCDelayTime:create(math.random(5,8))
    -- local showlightCallFunc = CCCallFunc:create(showLightAction)
    local boomDelay = CCDelayTime:create(math.random(6,8))
    local showBoomCallFunc = CCCallFunc:create(showBoomAction)
    -- local acArr = CCArray:create()
    -- acArr:addObject(lightDelay)
    -- acArr:addObject(showlightCallFunc)
    -- acArr:addObject(boomDelay)
    -- acArr:addObject(showBoomCallFunc)
    local particleSeq = CCSequence:createWithTwoActions(boomDelay,showBoomCallFunc)
    local particleRepeat = CCRepeatForever:create(particleSeq)
    bgSp:runAction(particleRepeat)

    -- 黄金开始有特效
    self:addGradeAction(gradeIconItem)
	-- 段位图标背景特效
    self:showBgAction(gradeIconItem:getPositionX(),gradeIconItem:getPositionY())

	local fontSize = 25
	if G_isLongLanguage()==true or G_getCurChoseLanguage()=="ja" or G_getCurChoseLanguage()=="thai" then
		fontSize = 18
	end

	-- 开赛时间
	local warTime = GetTTFLabelWrap(getlocal("killRace_war_time",{G_getDateStr(killRaceVoApi:getSeasonStartTime(),true,true),G_getDateStr(killRaceVoApi:getSeasonEndTime(),true,true)}),G_t11,CCSizeMake(G_VisibleSizeWidth-40-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	warTime:setAnchorPoint(ccp(0.5,0.5))
	warTime:setPosition(ccp(G_VisibleSizeWidth/2,height-35))
	self.mainBg:addChild(warTime)

	-- 战斗期及倒计时
	local matchStatus,cdTime = killRaceVoApi:getSeasonStatus()
	local dateLb = GetTTFLabelWrap(getlocal("killRace_match_status_"..matchStatus).."："..GetTimeForItemStrState(cdTime),G_t15,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	dateLb:setAnchorPoint(ccp(0.5,0.5))
	dateLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+15))
	dateLb:setTag(101)
	-- dateLb:setColor(G_ColorYellowPro)
	self.mainBg:addChild(dateLb)

	local function goTimeHandler()
		if self.mainBg then
			local label = self.mainBg:getChildByTag(101)
			if label then
				label = tolua.cast(self.mainBg:getChildByTag(101),"CCLabelTTF")
				if label then
					cdTime = cdTime - 1
					if cdTime<0 then
						local status,cdTimeNew = killRaceVoApi:getSeasonStatus()
						matchStatus = status
						cdTime = cdTimeNew
					end
					label:setString(getlocal("killRace_match_status_"..matchStatus).."："..GetTimeForItemStrState(cdTime))
				end
			end
		end
	end
	local goTimeDelay = CCDelayTime:create(1)
	local goTimeFunc = CCCallFunc:create(goTimeHandler)
	local goTimeSeq = CCSequence:createWithTwoActions(goTimeDelay,goTimeFunc)
	local goTimeRep = CCRepeatForever:create(goTimeSeq)
	dateLb:runAction(goTimeRep)

	local posX = 65
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		posX = 35
	end
	-- 当前段位
	local fontLb1 = GetTTFLabelWrap(getlocal("killRace_now_grade").."："..killRaceVoApi:getGradeName(killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue()),G_t5,CCSizeMake(230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	fontLb1:setAnchorPoint(ccp(0,1))
	fontLb1:setPosition(ccp(posX,height-455*bgSpScaleY))
	self.mainBg:addChild(fontLb1)

	-- 当前积分 
	local fontLb2 = GetTTFLabelWrap(getlocal("serverwar_reward_desc2",{killRaceVoApi:getNowPoint()}),G_t5,CCSizeMake(270,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	fontLb2:setAnchorPoint(ccp(0,1))
	fontLb2:setPosition(ccp(fontLb1:getPositionX(),fontLb1:getPositionY()-fontLb1:getContentSize().height-15))
	self.mainBg:addChild(fontLb2)

	-- 总击杀数
	local fontLb3 = GetTTFLabelWrap(getlocal("killRace_rank_total_kill_num",{killRaceVoApi:getTotalKillNum()}),G_t5,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	fontLb3:setAnchorPoint(ccp(0,1))
	fontLb3:setPosition(ccp(fontLb1:getPositionX(),fontLb2:getPositionY()-fontLb2:getContentSize().height-15))
	self.mainBg:addChild(fontLb3)

	-- 段位场战斗次数
	local fontLb4 = GetTTFLabelWrap(getlocal("killRace_grade_task_desc_3",{killRaceVoApi:getGradeName(killRaceVoApi:getMaxGrade()),killRaceVoApi:getTotalBattleNum()}),G_t5,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	fontLb4:setAnchorPoint(ccp(0,1))
	fontLb4:setPosition(ccp(fontLb1:getPositionX(),fontLb3:getPositionY()-fontLb4:getContentSize().height-15))
	self.mainBg:addChild(fontLb4)

	-- 介绍信息
	local function infoHandler()
		-- local size=20
		-- if G_isLongLanguage()==true then
		-- 	size=16
		-- end
	   	-- local td=smallDialog:new()
        local str1 = getlocal("killRace_play_info_1")
        local str2 = getlocal("killRace_play_info_2",{killRaceCfg.season,killRaceCfg.offSeason})
        local str3 = getlocal("killRace_play_info_3",{killRaceCfg.troopsNum})
        local str4 = getlocal("killRace_play_info_4")
        local str5 = getlocal("killRace_play_info_5")
        local str6 = getlocal("killRace_play_info_6")
        local str7 = getlocal("killRace_play_info_7")
        local str8 = getlocal("killRace_play_info_8")
        local str9 = getlocal("killRace_play_info_9")
        local str10 = getlocal("killRace_play_info_10")
        local str11 = getlocal("killRace_play_info_11")
		local str12 = getlocal("killRace_play_info_12")
        local tabStr = {" ",str11,str10,str9,str8,str7,str6,str5,str4,str3,str2,str1," "}
		if killRaceVoApi:checkOptOpen() == true then
			table.insert(tabStr,2,str12)
		end
		tabStr = G_reverseTable(tabStr)
		tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("shuoming"),tabStr,nil,G_getLS(22,20))
        -- local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,size,nil,nil,nil,true)
        -- sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler,11)
	infoItem:setPosition(ccp(width-65,height-50))


	local function GetButtonItemForKill(bgName1,bgName2,iconName,handler,btnWidth)
		local btnRect = CCRect(120,0,60,59)
	    local selectN = LuaCCScale9Sprite:createWithSpriteFrameName(bgName1,btnRect,function()end)
	    local selectS = LuaCCScale9Sprite:createWithSpriteFrameName(bgName2,btnRect,function()end)
	    local selectD = LuaCCScale9Sprite:createWithSpriteFrameName(bgName1,btnRect,function()end)

	    if btnWidth and selectN:getContentSize().width<btnWidth then
	    	selectN:setContentSize(CCSizeMake(btnWidth,selectN:getContentSize().height))
	    	selectS:setContentSize(CCSizeMake(btnWidth,selectN:getContentSize().height))
	    	selectD:setContentSize(CCSizeMake(btnWidth,selectN:getContentSize().height))
	    end

	    -- 按钮中间的图案
	    if iconName then
	        local iconSp = CCSprite:createWithSpriteFrameName(iconName)
	        iconSp:setPosition(ccp(selectN:getContentSize().width/4+35,selectN:getContentSize().height/2))
	        iconSp:setOpacity(200)
	        selectN:addChild(iconSp,1)

	        iconSp = CCSprite:createWithSpriteFrameName(iconName)
	        iconSp:setPosition(ccp(selectS:getContentSize().width/4+35,selectN:getContentSize().height/2))
	        selectS:addChild(iconSp,1)

	        iconSp = CCSprite:createWithSpriteFrameName(iconName)
	        iconSp:setPosition(ccp(selectD:getContentSize().width/4+35,selectN:getContentSize().height/2))
	        selectD:addChild(iconSp,1)
	    end
	           
	    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
	    menuItem3:registerScriptTapHandler(handler)
	    return menuItem3
	end

	-- 奖励按钮
	local function rewardHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:goToSubDialogHandler()
		killRaceVoApi:showRewardDialog(self.layerNum+1,self)
	end
	local menuItemDiffY = 0
	if G_VisibleSizeHeight>=1136 then
		menuItemDiffY = 14
	end
	local rewardItem = GetButtonItemForKill("killRace_btn.png","killRace_btn_down.png","killRace_reward_icon.png",rewardHandler)
	rewardItem:setPosition(ccp(width-rewardItem:getContentSize().width/2-28,height-bgSp:getContentSize().height*bgSpScaleY+rewardItem:getContentSize().height/2+menuItemDiffY))

	local cmSize=25
	if G_isLongLanguage()==true then
		cmSize=16
	end
	local rewardLb = GetTTFLabel(getlocal("award"),cmSize)
	rewardLb:setAnchorPoint(ccp(0,0.5))
	rewardLb:setPosition(ccp(rewardItem:getContentSize().width/2+20,rewardItem:getContentSize().height/2))
	rewardItem:addChild(rewardLb)

	-- 是否可领奖励
	if killRaceVoApi:getCanRewardNum()>0 then
		local numHeight=25
	    local iconWidth=36
	    local iconHeight=36
	    local unreadNum=killRaceVoApi:getCanRewardNum()
	    local newsNumLabel = GetTTFLabel(unreadNum,numHeight)
	    newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
	    local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function()end)
	    if newsNumLabel:getContentSize().width+10>iconWidth then
	        iconWidth=newsNumLabel:getContentSize().width+10
	    end
	    newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
	    newsIcon:ignoreAnchorPointForPosition(false)
	    newsIcon:setAnchorPoint(CCPointMake(1,0.5))
	    newsIcon:setPosition(ccp(rewardItem:getContentSize().width+5,rewardItem:getContentSize().height-5))
	    newsIcon:addChild(newsNumLabel,1)
	    newsNumLabel:setColor(G_ColorWhite)
	    newsNumLabel:setPosition(getCenterPoint(newsIcon))
	    rewardItem:addChild(newsIcon)
	end

	-- 集结点按钮
	local function troopsHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:goToSubDialogHandler()
		killRaceVoApi:showTroopPoolDialog(self.layerNum+1,self)
	end
	local troopsItem = GetButtonItemForKill("killRace_btn.png","killRace_btn_down.png","killRace_troop_icon.png",troopsHandler,292)
	troopsItem:setPosition(ccp(width-troopsItem:getContentSize().width/2-28,height-bgSp:getContentSize().height*bgSpScaleY+troopsItem:getContentSize().height/2+110+menuItemDiffY))

	local troopLb = GetTTFLabel(getlocal("killRace_troop_point"),cmSize)
	troopLb:setAnchorPoint(ccp(0,0.5))
	troopLb:setPosition(ccp(troopsItem:getContentSize().width/2+5,troopsItem:getContentSize().height/2))
	troopsItem:addChild(troopLb)

	-- 匹配的背景
    local marryBg =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
    marryBg:setContentSize(CCSizeMake(bgSp:getContentSize().width,height-bgSp:getContentSize().height*bgSpScaleY-112-15))
    marryBg:ignoreAnchorPointForPosition(false)
    marryBg:setAnchorPoint(ccp(0.5,0.5))
    local marryPosY = (height-bgSp:getContentSize().height*bgSpScaleY-112-15 )/2+112
	marryBg:setPosition(ccp(width/2,marryPosY))
    self.mainBg:addChild(marryBg)

	-- 匹配按钮
	local marryItem
	local marryBtnStr = getlocal("killRace_marry")
	local canMarry = true
	if killRaceVoApi:checkHasMarryInfo()==true then
		marryBtnStr = getlocal("killRace_troop_look_marry")
	end
	if killRaceVoApi:getSeasonStatus()~=1 then
		marryBtnStr = getlocal("killRace_match_status_2")
		canMarry = false
	end
	local function marryHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 引导下一步
	    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==42)then
	        otherGuideMgr:toNextStep()
	    end
		if killRaceVoApi:checkOptOpen() == true then
			local curNum, maxNum = killRaceVoApi:getBattleTimes()
			if curNum < 1 then
				G_showTipsDialog(getlocal("killRace_battleTimesPrompt2"))
				do return end
			end
		end
        if killRaceVoApi:getSeasonStatus()~=1 then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage2108"),28)
        	do return end
        end
        self:goToSubDialogHandler()
        local function showMarryInfo()
        	killRaceVoApi:showMarryInfoDialog(self.layerNum+1,nil,self)
        end
        if killRaceVoApi:checkHasMarryInfo()==true then
        	showMarryInfo()
        else
	        local function marryCallBack()
	        	if marryItem then
	        		local btnStrLb = tolua.cast(marryItem:getChildByTag(112),"CCLabelTTF") 
	        		if btnStrLb then
	        			btnStrLb:setString(getlocal("killRace_troop_look_marry"))
	        		end
	        	end
	        	killRaceVoApi:showMarrySmallDialog(self.layerNum+1,showMarryInfo)
	        end
	        killRaceVoApi:requestMarry(marryCallBack)
	    end
	end
	marryItem = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",marryHandler,nil,marryBtnStr,fontSize,112)
	marryItem:setPosition(ccp(width/2,marryPosY))
	marryItem:setEnabled(canMarry)

	if killRaceVoApi:checkOptOpen() == true then
		
		local curNum, maxNum = killRaceVoApi:getBattleTimes()
		self.battleTimesLb = G_addLb(self.mainBg, ccp(width/2, marryPosY+55), getlocal("killRace_battleTimes",{curNum, maxNum}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=3})

		local function buyBattleTimesHandler()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)

			if killRaceVoApi:getSeasonStatus() ~= 1 then
				G_showTipsDialog(getlocal("killRace_battleTimesPrompt3"))
				do return end
			end

			if killRaceVoApi:checkCanBuyBattleTimes() == false then
				G_showTipsDialog(getlocal("warDirect_buyTimesPrompt"))
				do return end
			end

			local gemsCost = killRaceVoApi:getBuyGemsCost()
			local addTimes = killRaceVoApi:getBuyAddTimes()
			local function confirm()
				if gemsCost > playerVoApi:getGems() then
					GemsNotEnoughDialog(nil,nil,gemsCost-playerVoApi:getGems(),self.layerNum+2,gemsCost)
				else
					local function rCallBack()
						if G_isNull(self.battleTimesLb) == false then
							local curNum, maxNum = killRaceVoApi:getBattleTimes()
							self.battleTimesLb:setString(getlocal("killRace_battleTimes",{curNum, maxNum}))
						end
						if G_isNull(self.addBtnItem) == false then
							self.addBtnItem:setPosition(G_getPx(self.battleTimesLb)+G_getW(self.battleTimesLb)/2+25, G_getPy(self.battleTimesLb))
						end
					end
					killRaceVoApi:requestBuyBattleTimes(rCallBack)
				end
            end
            G_showSureAndCancle2(self.layerNum+1,getlocal("killRace_battleTimesPrompt",{gemsCost, addTimes}),confirm)
		end
		self.addBtnItem = G_addBtn(self.mainBg, self.layerNum, ccp(0, 0), nil, "newUI_plusBtn.png","newUI_plusBtn.png", buyBattleTimesHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=8})
    	self.addBtnItem:setPosition(G_getPx(self.battleTimesLb)+G_getW(self.battleTimesLb)/2+25, G_getPy(self.battleTimesLb))
	end

	local menu = CCMenu:createWithItem(infoItem)
	menu:addChild(rewardItem)
	menu:addChild(troopsItem)
	menu:addChild(marryItem)
	menu:addChild(gradeIconItem)
	menu:setPosition(ccp(0,0))
	menu:setTouchPriority(-(self.layerNum-1)*20-2)
	self.mainBg:addChild(menu,6)
end

-- 显示部队赠送界面
function killRaceDialog:showTroopGiveDialog(troopTb)
	if troopTb then
		local content = {}
		for k,v in pairs (troopTb) do
			table.insert(content,{k,v})
		end
		killRaceVoApi:showKillRaceTroopGiveDialog(self.layerNum+2,content)
	end
end

-- 进入所有界面，需要隐藏此主页
function killRaceDialog:goToSubDialogHandler()
	self.keepTick=false
end

-- 返回到此主页
function killRaceDialog:backToMainDialogHandler()
	self.keepTick=true
end

function killRaceDialog:tick()
	if self.keepTick==true then
		if self.bgLayer and self.bgLayer:isVisible()==true then
			if battleScene and battleScene.isBattleing==true then
				do return end
			end
			if self.waitShowChangeTb and self.waitShowChangeTb[1]~=nil then
				for k,v in pairs(self.waitShowChangeTb) do
					local function showGivesHandler()
						if v.gives then
							self:showTroopGiveDialog(v.gives)
						end
					end
					killRaceVoApi:showGradeChangeSmallDialog(self.layerNum+2,v.info,showGivesHandler)
					do break end
				end
				self.waitShowChangeTb = {}
			end
		end
	end
end

function killRaceDialog:addGradeAction(parent)

	local nowGrade = killRaceVoApi:getNowGrade()
	if nowGrade<3 then
		do return end
	end

	local unitTime = 0.08
	local actionSp
	local pzArr
	local nameStr
	local frame
	local animation
	local animate
	local repeatForever

	if nowGrade==3 then

		local lightSp = CCSprite:createWithSpriteFrameName("kr_action_"..nowGrade.."_1_1.png")
		lightSp:setAnchorPoint(ccp(0.5,0))
		lightSp:setPosition(ccp(parent:getContentSize().width/2,48))
		parent:addChild(lightSp)

		pzArr=CCArray:create()
		for kk=1,20 do
		    nameStr = "kr_action_"..nowGrade.."_1_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		local waitTime = 3
		local delay1 = CCDelayTime:create(unitTime*12+waitTime)
		local seq = CCSequence:createWithTwoActions(animate,delay1)
		repeatForever=CCRepeatForever:create(seq)
		lightSp:runAction(repeatForever)

		local wingSp = CCSprite:createWithSpriteFrameName("kr_action_"..nowGrade.."_2_1.png")
		wingSp:setAnchorPoint(ccp(0.5,0.5))
		wingSp:setPosition(ccp(parent:getContentSize().width/2,parent:getContentSize().height/2-2))
		wingSp:setScaleX(1.01)
		parent:addChild(wingSp)

		pzArr=CCArray:create()
		for kk=1,11 do
		    nameStr = "kr_action_"..nowGrade.."_2_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		delay1 = CCDelayTime:create(unitTime*21)
		local delay2 = CCDelayTime:create(waitTime)
		local acArr = CCArray:create()
		acArr:addObject(delay1)
		acArr:addObject(animate)
		acArr:addObject(delay2)
		seq = CCSequence:create(acArr)
		repeatForever=CCRepeatForever:create(seq)
		wingSp:runAction(repeatForever)

	elseif nowGrade==4 then
		local fireSp = CCSprite:createWithSpriteFrameName("kr_action_"..nowGrade.."_1_1.png")
		fireSp:setAnchorPoint(ccp(0.5,1))
		fireSp:setPosition(ccp(parent:getContentSize().width/2,parent:getContentSize().height+33))
		fireSp:setScaleX(0.95)
		parent:addChild(fireSp)

		pzArr=CCArray:create()
		for kk=1,20 do
		    nameStr = "kr_action_"..nowGrade.."_1_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		repeatForever=CCRepeatForever:create(animate)
		fireSp:runAction(repeatForever)

		local lightSp = CCSprite:createWithSpriteFrameName("kr_action_"..nowGrade.."_2_1.png")
		lightSp:setAnchorPoint(ccp(0.5,0))
		lightSp:setPosition(ccp(parent:getContentSize().width/2,50))
		parent:addChild(lightSp)

		pzArr=CCArray:create()
		for kk=1,16 do
		    nameStr = "kr_action_"..nowGrade.."_2_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		local waitTime = 3
		local delay1 = CCDelayTime:create(unitTime*19+waitTime)
		local seq = CCSequence:createWithTwoActions(animate,delay1)
		repeatForever=CCRepeatForever:create(seq)
		lightSp:runAction(repeatForever)

		local wingSp = CCSprite:createWithSpriteFrameName("kr_action_"..nowGrade.."_3_1.png")
		wingSp:setAnchorPoint(ccp(0.5,1))
		wingSp:setPosition(ccp(parent:getContentSize().width/2,parent:getContentSize().height-23))
		wingSp:setScaleX(0.95)
		parent:addChild(wingSp)

		pzArr=CCArray:create()
		for kk=1,18 do
		    nameStr = "kr_action_"..nowGrade.."_3_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		delay1 = CCDelayTime:create(unitTime*17)
		local delay2 = CCDelayTime:create(waitTime)
		local acArr = CCArray:create()
		acArr:addObject(delay1)
		acArr:addObject(animate)
		acArr:addObject(delay2)
		seq = CCSequence:create(acArr)
		repeatForever=CCRepeatForever:create(seq)
		wingSp:runAction(repeatForever)
	elseif nowGrade==5 then

		local fireSp = CCSprite:createWithSpriteFrameName("kr_action_"..nowGrade.."_3_1.png")
		fireSp:setAnchorPoint(ccp(0.5,1))
		fireSp:setPosition(ccp(parent:getContentSize().width/2,parent:getContentSize().height+17))
		parent:addChild(fireSp)

		pzArr=CCArray:create()
		for kk=1,15 do
		    nameStr = "kr_action_"..nowGrade.."_3_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		repeatForever=CCRepeatForever:create(animate)
		fireSp:runAction(repeatForever)

		local lightSp = CCSprite:createWithSpriteFrameName("kr_action_"..nowGrade.."_1_1.png")
		lightSp:setAnchorPoint(ccp(0.5,0))
		lightSp:setPosition(ccp(parent:getContentSize().width/2,38))
		parent:addChild(lightSp)

		pzArr=CCArray:create()
		for kk=1,16 do
		    nameStr = "kr_action_"..nowGrade.."_1_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		local waitTime = 3
		local delay1 = CCDelayTime:create(unitTime*20+waitTime)
		local seq = CCSequence:createWithTwoActions(animate,delay1)
		repeatForever=CCRepeatForever:create(seq)
		lightSp:runAction(repeatForever)

		local wingSp = CCSprite:createWithSpriteFrameName("kr_action_"..nowGrade.."_2_1.png")
		wingSp:setAnchorPoint(ccp(0.5,1))
		wingSp:setPosition(ccp(parent:getContentSize().width/2,parent:getContentSize().height-30))
		parent:addChild(wingSp)

		pzArr=CCArray:create()
		for kk=1,19 do
		    nameStr = "kr_action_"..nowGrade.."_2_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		delay1 = CCDelayTime:create(unitTime*17)
		local delay2 = CCDelayTime:create(waitTime)
		local acArr = CCArray:create()
		acArr:addObject(delay1)
		acArr:addObject(animate)
		acArr:addObject(delay2)
		seq = CCSequence:create(acArr)
		repeatForever=CCRepeatForever:create(seq)
		wingSp:runAction(repeatForever)
	end
end

function killRaceDialog:showBgAction(centerPosX,centerPosY)


	for k=1,3 do
		local picName = ""
		local startScale = 0.7
		local endScale = 1.08
		local time = 1.5
		local startOpacity = 150
		if k==1 then -- 外部圆圈
			picName = "kr_effect_circle.png"
		elseif k==2 then -- 内部小方形框
			startOpacity = 255
			startScale = 0.5
			endScale = 1.1
			time = 1.5
			picName = "kr_effect_rect.png"
		elseif k==3 then -- 内部大方形框
			startScale = 1
			endScale = 1.5
			time = 1.5
			picName = "kr_effect_rect.png"
		end
		local circleSp = CCSprite:createWithSpriteFrameName(picName)
		circleSp:setAnchorPoint(ccp(0.5,0.5))
		circleSp:setPosition(ccp(centerPosX,centerPosY))
		circleSp:setScale(startScale)
		circleSp:setOpacity(0)
		self.mainBg:addChild(circleSp)

		local circleFadeTo1 = CCFadeTo:create(time/2,startOpacity)
		local circleFadeTo2 = CCFadeTo:create(time/2,0)
		local fadeSeq = CCSequence:createWithTwoActions(circleFadeTo1,circleFadeTo2)
		local circleScale = CCScaleTo:create(time,endScale,endScale)
		local circleSpawn = CCSpawn:createWithTwoActions(fadeSeq,circleScale)
		local function resetCircleScale()
			if circleSp then
				circleSp:setOpacity(0)
				circleSp:setScale(startScale)
			end
		end
		local circleCallFunc = CCCallFunc:create(resetCircleScale)
		local circleSeq = CCSequence:createWithTwoActions(circleSpawn,circleCallFunc)
		local circleRepeat = CCRepeatForever:create(circleSeq)
		circleSp:runAction(circleRepeat)
	end

	local unitTime = 0.14
	local actionSp
	local pzArr
	local nameStr
	local frame
	local animation
	local animate
	local repeatForever

	for k=1,4 do -- 方形四角
		local actionSp = CCSprite:createWithSpriteFrameName("kr_effect_1_1.png")
		actionSp:setAnchorPoint(ccp(0.5,0.5))
		if k==1 then -- 左上角
			actionSp:setPosition(ccp(centerPosX-65,centerPosY+65))
		elseif k==2 then -- 右上角
			actionSp:setPosition(ccp(centerPosX+65,centerPosY+65))
			actionSp:setFlipX(true)
		elseif k==3 then -- 左下角
			actionSp:setPosition(ccp(centerPosX-65,centerPosY-65))
			actionSp:setFlipY(true)
		else -- 右下角
			actionSp:setPosition(ccp(centerPosX+65,centerPosY-65))
			actionSp:setFlipX(true)
			actionSp:setFlipY(true)
		end
		actionSp:setOpacity(150)
		self.mainBg:addChild(actionSp)
		
		pzArr=CCArray:create()
		for kk=1,10 do
		    nameStr = "kr_effect_1_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		repeatForever=CCRepeatForever:create(animate)
		actionSp:runAction(repeatForever)
	end

	for k=1,4 do -- 外部大箭头
		local actionSp = CCSprite:createWithSpriteFrameName("kr_effect_2_1.png")
		actionSp:setAnchorPoint(ccp(0.5,0.5))
		if k==1 then -- 上
			actionSp:setPosition(ccp(centerPosX,centerPosY+145))
		elseif k==2 then -- 下
			actionSp:setPosition(ccp(centerPosX,centerPosY-145))
			actionSp:setFlipY(true)
		elseif k==3 then -- 左
			actionSp:setPosition(ccp(centerPosX-145,centerPosY))
			actionSp:setRotation(-90)
		else -- 右
			actionSp:setPosition(ccp(centerPosX+145,centerPosY))
			actionSp:setRotation(90)
		end
		actionSp:setOpacity(150)
		self.mainBg:addChild(actionSp)
		
		pzArr=CCArray:create()
		for kk=1,10 do
		    nameStr = "kr_effect_2_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		repeatForever=CCRepeatForever:create(animate)
		actionSp:runAction(repeatForever)
	end

	for k=1,4 do -- 内部小箭头
		local actionSp = CCSprite:createWithSpriteFrameName("kr_effect_3_1.png")
		actionSp:setAnchorPoint(ccp(0.5,0.5))
		if k==1 then -- 上
			actionSp:setPosition(ccp(centerPosX,centerPosY+95))
			actionSp:setRotation(90)
		elseif k==2 then -- 下
			actionSp:setPosition(ccp(centerPosX,centerPosY-95))
			actionSp:setRotation(-90)
		elseif k==3 then -- 左
			actionSp:setPosition(ccp(centerPosX-95,centerPosY))
		else -- 右
			actionSp:setPosition(ccp(centerPosX+95,centerPosY))
			actionSp:setFlipX(true)
		end
		actionSp:setOpacity(150)
		self.mainBg:addChild(actionSp)
		
		pzArr=CCArray:create()
		for kk=1,10 do
		    nameStr = "kr_effect_3_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		repeatForever=CCRepeatForever:create(animate)
		actionSp:runAction(repeatForever)
	end

	for k=1,4 do -- 半弧线四角
		local actionSp = CCSprite:createWithSpriteFrameName("kr_effect_4_1.png")
		actionSp:setAnchorPoint(ccp(0.5,0.5))
		if k==1 then -- 左上角
			actionSp:setPosition(ccp(centerPosX-120,centerPosY+120))
			actionSp:setRotation(-41)
		elseif k==2 then -- 右上角
			actionSp:setPosition(ccp(centerPosX+120,centerPosY+120))
			actionSp:setRotation(49)
		elseif k==3 then -- 左下角
			actionSp:setPosition(ccp(centerPosX-120,centerPosY-120))
			actionSp:setRotation(41)
			actionSp:setFlipY(true)
		else -- 右下角
			actionSp:setPosition(ccp(centerPosX+120,centerPosY-120))
			actionSp:setRotation(-41)
			actionSp:setFlipY(true)
			actionSp:setFlipX(true)
		end
		actionSp:setOpacity(150)
		self.mainBg:addChild(actionSp)	
		
		pzArr=CCArray:create()
		for kk=1,10 do
		    nameStr = "kr_effect_4_"..kk..".png"
		    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		    pzArr:addObject(frame)
		end
		animation=CCAnimation:createWithSpriteFrames(pzArr)
		animation:setDelayPerUnit(unitTime)
		animate=CCAnimate:create(animation)
		repeatForever=CCRepeatForever:create(animate)
		actionSp:runAction(repeatForever)
	end
end

function killRaceDialog:dispose()
	eventDispatcher:removeEventListener("killRace.main.refresh",self.refreshListener)
	self.refreshListener = nil

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.mainBg = nil
	self.waitShowChangeTb = nil
	self.keepTick = nil -- 是否执行tikc方法

    G_rp("public/killRace/killRaceImage")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/killRace/killRaceEffectImage1.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/killRace/killRaceEffectImage1.pvr.ccz")

	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/killRace/killRaceEffectImage2.plist")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/killRace/killRaceEffectImage2.pvr.ccz")

    self = nil
end





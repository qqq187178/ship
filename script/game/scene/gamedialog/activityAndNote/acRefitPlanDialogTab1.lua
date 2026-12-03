acRefitPlanDialogTab1={}

function acRefitPlanDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
	self.fastTickIndex=nil
	return nc
end

function acRefitPlanDialogTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.rate=acRefitPlanVoApi:getBigrewardsRate()
	
	self:initShenHe()
	self:initTitle()
	self:initMid()
	self:initMid2()
	self:initEnd()
	return self.bgLayer
end

function acRefitPlanDialogTab1:initTitle()
  local titleW = G_VisibleSizeWidth - 20
  
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local backSprie =CCSprite:create("public/activity_common_title_bkg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  
  backSprie:setAnchorPoint(ccp(0.5,1))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
  self.bgLayer:addChild(backSprie)

  local lineSp1=CCSprite:createWithSpriteFrameName("battle_result_line.png")
	lineSp1:setAnchorPoint(ccp(0.5,0.5))
	lineSp1:setScaleX((G_VisibleSizeWidth-50)/lineSp1:getContentSize().width)
	lineSp1:setPosition(ccp(G_VisibleSizeWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+2))
	self.bgLayer:addChild(lineSp1,1)

  local tankIdStr = acRefitPlanVoApi:getTankId()
	local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))
	local iconUrl = tankCfg[tankId].iconBig
  local girlSp =CCSprite:createWithSpriteFrameName(iconUrl)
  girlSp:setAnchorPoint(ccp(0,1))
  girlSp:setScale(0.4)
  girlSp:setPosition(ccp(10, G_VisibleSizeHeight - 190))
  self.bgLayer:addChild(girlSp)

  local titileH = backSprie:getContentSize().height
  local function touch(tag,object)
    PlayEffect(audioCfg.mouseClick)
    -- local tabStr={};
    local tabColor ={};
    local td=smallDialog:new()
    local sd=smallDialog:new()
	local dialogLayer=sd:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
	sceneGame:addChild(dialogLayer,self.layerNum+1)
  end
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
  menuItemDesc:setScale(0.8)
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(titleW - 60, titileH-30))
  backSprie:addChild(menuDesc,1)
  
  
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
  timeTime:setAnchorPoint(ccp(0.5,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(titleW * 0.6, titileH -5))
  backSprie:addChild(timeTime,3)
  local vo = acRefitPlanVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.6, titileH - 30)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
  end

  local version = acRefitPlanVoApi:getAcVo().version
  local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-250,90),self.versionStrs,24,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,0.5))
  desLabel:setPosition(ccp(200, titileH/2-70))
  backSprie:addChild(desLabel,5)
end

function acRefitPlanDialogTab1:initMid()
	local sy = G_VisibleSizeHeight-365

	local tankBg = LuaCCScale9Sprite:createWithSpriteFrameName("acRefitPlan_bkg.png",CCRect(20, 20, 10, 10),function()end)
	local size=CCSizeMake(self.bgLayer:getContentSize().width-260,150)
	tankBg:setContentSize(size)
	tankBg:setAnchorPoint(ccp(0,0))
	tankBg:setPosition(ccp(25,sy-100))
	self.bgLayer:addChild(tankBg)

	local str1 = getlocal("activity_refitplan_desc1")
    local str2 = getlocal("activity_refitplan_desc2")
    local str3 = getlocal("activity_refitplan_desc3")
    if G_getCurChoseLanguage()=="in" then
        local lab1=GetTTFLabel(str1,25)
        lab1:setAnchorPoint(ccp(0,0.5))
        lab1:setPosition(ccp(30,sy+20))
        lab1:setColor(G_ColorRed)
        self.bgLayer:addChild(lab1)

        local lab2=GetTTFLabel(str2,30)
        lab2:setAnchorPoint(ccp(0,0.5))
        lab2:setPosition(ccp(30+lab1:getContentSize().width,sy+20))
        lab2:setColor(ccc3(12,255,0))
        self.bgLayer:addChild(lab2)

        local lab3=GetTTFLabel(str3,25)
        lab3:setAnchorPoint(ccp(0,0.5))
        lab3:setPosition(ccp(30,sy-10))
        lab3:setColor(G_ColorRed)
        self.bgLayer:addChild(lab3)
    else
        AddChildColorLab2(30, sy, self.bgLayer, {str1,str2,str3}, {G_ColorRed,ccc3(12,255,0),G_ColorRed},{25,30,25})
    end
    local posx = G_VisibleSizeWidth-280
    local posy=sy-20
    if G_getCurChoseLanguage()=="nl" then
        posx=G_VisibleSizeWidth-220
    elseif G_getCurChoseLanguage()=="in" or G_getCurChoseLanguage()=="en" then
        posx=G_VisibleSizeWidth-250
        posy=sy-30
    end
    local beishu=acRefitPlanVoApi:getBigrewardsRate()
    self.rewardRateLb=GetBMLabel("*"..beishu,G_FontAlliance)
    self.rewardRateLb:setScale(0.5)
	self.rewardRateLb:setAnchorPoint(ccp(1,0))
	self.rewardRateLb:setPosition(ccp(posx,posy))
	self.bgLayer:addChild(self.rewardRateLb)
	self.rewardRateLbScale = 0.5

	local descSz = 25
	local btnSz=20
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        descSz = 16
        btnSz=16
    end
	local bigRewardProLb=GetTTFLabelWrap(self.descStr,descSz,CCSizeMake(360,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	bigRewardProLb:setAnchorPoint(ccp(0,0))
	bigRewardProLb:setPosition(ccp(50,sy-70))
	self.bgLayer:addChild(bigRewardProLb)
	
	local scale = 0.7
	--显示奖励预览
	local function touchReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNationalDayAwardDialog"
        local bigRewardsCfg=acRefitPlanVoApi:getBigRewardsCfg()
        local award = FormatItem(bigRewardsCfg,nil, true)
        local sd=acNationalDayAwardDialog:new()
        sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),award)
    end

    -- local awardBtn=GetButtonItem("olympic_worldBtnadd.png","olympic_worldBtnadd.png","olympic_worldBtnadd.png",touchReward,nil,getlocal("BossBattle_lookReward"),25,11)
    local awardBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",touchReward,nil,"",25,11)
    awardBtn:setScale(scale)
    awardBtn:setAnchorPoint(ccp(1,0))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(G_VisibleSizeWidth-40,sy-60))
    self.bgLayer:addChild(awardMenu)

    local lastLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),btnSz)
    lastLb:setAnchorPoint(ccp(0.5,0))
    lastLb:setPosition(ccp(awardMenu:getPositionX()-awardBtn:getContentSize().width*0.5+10,awardMenu:getPositionY()-20))
    self.bgLayer:addChild(lastLb)
    lastLb:setColor(ccc3(12,255,0))

    -- 添加抽奖记录
    local function callback()
        local function showNoRecord()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
        end
        local log = acRefitPlanVoApi:getAwardHistory()
        if log==nil or log[1]==nil then
            showNoRecord()
            do return end
        end

        local record={}
        --G_dayin(log)
        for k,v in pairs(log) do
            reward=FormatItem(v[1])
            local color = {G_ColorWhite}
            local titleS = getlocal("activity_refitplan_chou_one")
            if v[4] and v[4]~=1 then
            	titleS = getlocal("activity_refitplan_chou_ten")
            end
            if v[3] and v[3]==true and v[4] and v[4]==1 then
            	titleS = titleS..getlocal("activity_refitplan_chou_one_ten")
            	color = {G_ColorYellowPro}
            end
            table.insert(record,{award=reward,desc=titleS,time=v[2],colorTb=color})
        end
        -- local function sortFunc(a,b)
        --     if a and b and a.time and b.time then
        --         return tonumber(a.time)>tonumber(b.time)
        --     end
        -- end
        -- table.sort(record,sortFunc)
        local function confirmHandler()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,20)
    end

    local heroInfoItem = GetButtonItem("acRefitPlan_award_btn.png","acRefitPlan_award_btn.png","acRefitPlan_award_btn.png",callback,11,nil,nil)
    -- heroInfoItem:setScale(scale)
    heroInfoItem:setAnchorPoint(ccp(1,0))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(awardMenu:getPositionX()-heroInfoItem:getContentSize().width,awardMenu:getPositionY()))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabel(getlocal("activity_customLottery_RewardRecode"),btnSz)
    lastLb2:setAnchorPoint(ccp(0.5,0))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()-heroInfoItem:getContentSize().width*0.5,heroMenu:getPositionY()-20))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))
end

function acRefitPlanDialogTab1:initMid2()
	local cellHeight = G_VisibleSizeHeight-620
	local function nilFunc( ... )
				
	end 
	local tankBg = LuaCCScale9Sprite:createWithSpriteFrameName("acRefitPlan_bkg.png",CCRect(20, 20, 10, 10),nilFunc)
	local size=CCSizeMake(G_VisibleSizeWidth-50,cellHeight-10)
	tankBg:setContentSize(size)
	tankBg:setAnchorPoint(ccp(0,0))
	tankBg:setPosition(ccp(25,160))
	self.bgLayer:addChild(tankBg)

	local tankSp = LuaCCSprite:createWithSpriteFrameName("acRefitPlan_ship_bkg.png",nilFunc)
	tankSp:setAnchorPoint(ccp(1,0.5))
	-- tankSp:setScale(1.8)
	tankSp:setPosition(tankBg:getContentSize().width-20,tankBg:getContentSize().height*0.5)
	tankBg:addChild(tankSp)

	local tankIdStr = acRefitPlanVoApi:getTankId()
	local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))

	local function touchaTank()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(nil,tankId,self.layerNum+1)

	end

	local iconUrl = tankCfg[tankId].iconBig
	local girlSp = LuaCCSprite:createWithSpriteFrameName(iconUrl,touchaTank)
	girlSp:setTouchPriority(-(self.layerNum-1)*20-4)
	girlSp:setAnchorPoint(ccp(1,0.5))
	girlSp:setScale(0.8)
	girlSp:setPosition(ccp(tankBg:getContentSize().width-20, tankBg:getContentSize().height*0.5))
	tankBg:addChild(girlSp)

	local sh = 5
	local midH = 10
	if G_isIphone5()==true or G_isIphoneX() == true then
        sh = 30
        midH = 50
    end

	-- --播放动画按钮 first
	-- local function touchAction(tag,object )
	-- -- 	local battleStr=acDiancitankeVoApi:returnTankData()
	-- -- 	local report=G_Json.decode(battleStr)
	-- -- 	local isAttacker=true
	-- -- 	local data={data={report=report},isAttacker=isAttacker,isReport=true}
	-- -- 	battleScene:initData(data)
	-- end 
	-- local actionTouchFir = GetButtonItem("acRefitPlan_fightPlayBtn_down.png","acRefitPlan_fightPlayBtn.png","acRefitPlan_fightPlayBtn_down.png",touchAction,nil,nil,0)
	-- actionTouchFir:setAnchorPoint(ccp(1,0))
	-- local actionTouchFirMenu = CCMenu:createWithItem(actionTouchFir)
	-- actionTouchFirMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	-- actionTouchFirMenu:setPosition(ccp(tankBg:getContentSize().width-20,sh))
	-- tankBg:addChild(actionTouchFirMenu)

	
	local aid,tankID = acRefitPlanVoApi:getTankID()
	if tankID then
		local addY = 80
		local cfg = tankCfg[tankID]
		local iconWidth = 100
		local attackSp = CCSprite:createWithSpriteFrameName("pro_ship_attack.png");
		attackSp:setAnchorPoint(ccp(0,0.5));
		attackSp:setPosition(ccp(25,cellHeight-addY))
		attackSp:setScale(77/attackSp:getContentSize().height)
		tankBg:addChild(attackSp,2)

		local attLb2=GetTTFLabel(getlocal("sample_challenge_tech_name_2"),25)
		attLb2:setAnchorPoint(ccp(0,0))
		attLb2:setPosition(ccp(25+iconWidth,cellHeight-addY))
		tankBg:addChild(attLb2)

		local attLb=GetTTFLabel(cfg.attack,25)
		attLb:setAnchorPoint(ccp(0,1))
		attLb:setPosition(ccp(25+iconWidth,cellHeight-addY))
		tankBg:addChild(attLb)

		local lifeSp = CCSprite:createWithSpriteFrameName("pro_ship_life.png");
		lifeSp:setAnchorPoint(ccp(0,0.5))
		lifeSp:setPosition(ccp(25,cellHeight-addY-80-midH))
		lifeSp:setScale(77/lifeSp:getContentSize().height)
		tankBg:addChild(lifeSp,2)

		local lifeLb2=GetTTFLabel(getlocal("sample_challenge_tech_name_3"),25)
		lifeLb2:setAnchorPoint(ccp(0,0))
		lifeLb2:setPosition(ccp(25+iconWidth,cellHeight-addY-80-midH))
		tankBg:addChild(lifeLb2)

		local lifeLb=GetTTFLabel(cfg.life,25)
		lifeLb:setAnchorPoint(ccp(0,1))
		lifeLb:setPosition(ccp(25+iconWidth,cellHeight-addY-80-midH))
		tankBg:addChild(lifeLb)

		local buffLabel
	    local skillName
        require "luascript/script/config/gameconfig/abilityCfg"
		if cfg.abilityID~=nil and abilityCfg[cfg.abilityID]~=nil then
			local desSz = 25
			local skillIcon=abilityCfg[cfg.abilityID][tonumber(cfg.abilityLv)].icon
			local attackTypeSp = CCSprite:createWithSpriteFrameName(skillIcon);
			attackTypeSp:setAnchorPoint(ccp(0,0.5));
			attackTypeSp:setPosition(ccp(25,cellHeight-addY-160-midH*2))
			attackTypeSp:setScale(77/lifeSp:getContentSize().height)
			tankBg:addChild(attackTypeSp,2)

			local attTypeLb2=GetTTFLabel(getlocal("skillTab"),desSz)
			attTypeLb2:setAnchorPoint(ccp(0,0))
			attTypeLb2:setPosition(ccp(25+iconWidth,cellHeight-addY-160-midH*2))
			tankBg:addChild(attTypeLb2)

			local skillName=abilityCfg[cfg.abilityID][tonumber(cfg.abilityLv)].name
			local attTypeLb=GetTTFLabelWrap(getlocal(skillName),desSz,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			attTypeLb:setAnchorPoint(ccp(0,1))
			attTypeLb:setPosition(ccp(25+iconWidth,cellHeight-addY-160-midH*2))
			tankBg:addChild(attTypeLb)
		end

		if cfg.buffShow~=nil and cfg.buffShow[1]~=nil and cfg.buffvalue~=nil then

			local value
	        if tonumber(cfg.buffvalue)<1 then
	            value=tonumber(cfg.buffvalue)*100
	        else
	            value=tonumber(cfg.buffvalue)
	        end

	        local desSz = 20
		    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		        desSz = 14
		    end

			local buffStr = getlocal("tank_gh_des_"..cfg.buffShow[1],{value})
			local str=getlocal("activity_refitPlanT99_buff")..buffStr
			 buffLabel= GetTTFLabelWrap(str,desSz,CCSizeMake(tankBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
			buffLabel:setAnchorPoint(ccp(0,0))
			buffLabel:setPosition(ccp(25,sh))
			tankBg:addChild(buffLabel)
		end
	end
end

function acRefitPlanDialogTab1:initEnd()
	local function cellClick( ... )
				-- body
	end 

	local rewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("RegistrationAwardsBox.png",CCRect(40, 40, 1, 1),cellClick)
	rewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,188))
	rewardBg:ignoreAnchorPointForPosition(false)
	rewardBg:setAnchorPoint(ccp(0.5,0))
	rewardBg:setIsSallow(false)
	rewardBg:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(rewardBg)
	rewardBg:setPosition(ccp(G_VisibleSizeWidth*0.5,30))
	rewardBg:setOpacity(0)

	local gemCost=acRefitPlanVoApi:getLotteryOnceCost()--cfg.serverreward.gemCost
	local oneGems=gemCost				--一次抽奖需要金币
	local tenGems=acRefitPlanVoApi:getLotteryTenCost()			--十次抽奖需要金币

	local function btnCallback(tag,object)
		-- if self and self.tv1 and self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
  			if G_checkClickEnable()==false then
		        do
		            return
		        end
		    else
		        base.setWaitTime=G_getCurDeviceMillTime()
		    end 

		    PlayEffect(audioCfg.mouseClick)

		    local vo=acRefitPlanVoApi:getAcVo()
			local free=0							--是否是第一次免费
			if acRefitPlanVoApi:isToday()==true then
				free=1
			end

			local num
			if tag==1 then
				if free==1 and playerVoApi:getGems()<oneGems then
					GemsNotEnoughDialog(nil,nil,oneGems-playerVoApi:getGems(),self.layerNum+1,oneGems)
					do return end
				end
				num=1
			elseif tag==2 then
				if playerVoApi:getGems()<tenGems then
					GemsNotEnoughDialog(nil,nil,tenGems-playerVoApi:getGems(),self.layerNum+1,tenGems)
					do return end
				end
				num=10
			end
			
			local function lotteryCallback(fn,data)
		        local ret,sData=base:checkServerData(data)
		        if ret==true then
		        	if sData.data==nil then
		        		do return end
		        	end
		        	
		        	local vo=acRefitPlanVoApi:getAcVo()
					local free=0							--是否是第一次免费
					if acRefitPlanVoApi:isToday()==true then
						free=1
					end
		        	if tag==1 then
		        		if free==1 then
		            		playerVoApi:setValue("gems",playerVoApi:getGems()-oneGems)
		            	end
		            elseif tag==2 then
						playerVoApi:setValue("gems",playerVoApi:getGems()-tenGems)
					end

					--刷新活动数据
		        	local tipStr=""
		        	local getTank1=false
		        	local getTank2=false
		        	if sData.data["refitPlanT99"]["clientReward"] then
						local awardData=sData.data["refitPlanT99"]["clientReward"]
						local tankIdStr = acRefitPlanVoApi:getTankId()
						local tankId=(tonumber(tankIdStr) or tonumber(RemoveFirstChar(tankIdStr)))

                        local isHasT99=false
						local content = {}
						local msgContent = {}
						for k,v in pairs(awardData) do
							local award = {}
							local name,pic,desc,id,index,eType,equipId=getItem(v.t,v.p)
							local num=v.n
							local point = v.r
							local award={name=name,num=num,pic=pic,desc=desc,id=id,type=v.p,index=index,key=v.t,eType=eType,equipId=equipId}
							G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
							local descStr = getlocal("active_lottery_reward_tank",{name,"*"..num})
							if v.n>9 then
								descStr = descStr..getlocal("activity_refitplan_ten_award")
								table.insert(msgContent,{descStr,G_ColorYellowPro})
							else
								table.insert(msgContent,{descStr,G_ColorWhite})
							end
							table.insert(content,{award=award,point=point})

                            if v.t==tankIdStr and v.p=="o" and v.n>9 then
                                isHasT99=true
                            end
						end

                        if isHasT99==true then
                            --聊天公告
                            local nameData={key=tankCfg[tankId].name,param={}}
                            local acName = getlocal("activity_refitplan_title_v1")
                            local version = acRefitPlanVoApi:getAcVo().version
							if version then
								acName = getlocal("activity_refitplan_title_v"..version)
							end
                            local message={key="chatSystemMessage18",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),acName,nameData}}
                            chatVoApi:sendSystemMessage(message)
                        end
                        -- sData.data.refitPlanT99={}
                        -- sData.data.refitPlanT99.hReward={{p={p965=1}}}
                        local bottomStr=""
	                    if base.harmonyversion==1 and sData.data.refitPlanT99 and sData.data.refitPlanT99.hReward then
	                        local rd=FormatItem(sData.data.refitPlanT99.hReward[1])[1]
	                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
	                        bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
	                    end
						acRefitPlanVoApi:updateData(sData.data["refitPlanT99"])
						if content and SizeOfTable(content)>1 then
                            local function confirmHandler(index)
                            	local rate= acRefitPlanVoApi:getBigrewardsRate()
                            	-- if rate>self.rate then
                            	-- 	self:initChangeEff(self.rate,rate)
                            	-- else
                            		self.rate=rate
                            		self:refresh()
                            	-- end
                            end
                            smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,true,msgContent,nil,nil,nil,true,nil,nil,bottomStr)
                            -- smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),content,nil,true,self.layerNum+1,sureFun,true,true,nil,true,nil,msgContent,nil,nil,nil,nil,nil,true)
                        else
                        	self:showAward(content[1].award, content[1].award.num>9, bottomStr)
                        end
					end
					
					
		        end
			end
		    socketHelper:activityRefitPlanReward(num,free,lotteryCallback)
		-- end
		
	end

	local leftPosX=rewardBg:getContentSize().width/2-150
	local rightPosX=rewardBg:getContentSize().width/2+150

	local lbY=80
	local goldSp1=CCSprite:createWithSpriteFrameName("IconGold.png")
	goldSp1:setAnchorPoint(ccp(1,0.5))
    goldSp1:setPosition(ccp(leftPosX-10,lbY))
    rewardBg:addChild(goldSp1)
    goldSp1:setScale(1.5)
    self.goldSp1 = goldSp1

	local gemsLabel1=GetTTFLabel(oneGems,25)
	gemsLabel1:setAnchorPoint(ccp(0,0.5))
    gemsLabel1:setPosition(ccp(leftPosX,lbY))
    rewardBg:addChild(gemsLabel1,1)
    self.gemsLabel1 = gemsLabel1

	local goldSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
	goldSp2:setAnchorPoint(ccp(1,0.5))
    goldSp2:setPosition(ccp(rightPosX-10,lbY))
    rewardBg:addChild(goldSp2)
    goldSp2:setScale(1.5)

	local gemsLabel2=GetTTFLabel(tenGems,25)
	gemsLabel2:setAnchorPoint(ccp(0,0.5))
    gemsLabel2:setPosition(ccp(rightPosX,lbY))
    rewardBg:addChild(gemsLabel2,1)
    
    local BtnStrSize = 25
    if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="ru" then
        BtnStrSize = 20
    elseif G_getCurChoseLanguage() =="fr" then
        BtnStrSize = 20
    end

	local btnY=30
	local lotteryOneBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",btnCallback,1,self.btnLab1,BtnStrSize)
	lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu=CCMenu:createWithItem(lotteryOneBtn)
    lotteryMenu:setPosition(ccp(leftPosX,btnY))
    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu,2)

	local lotteryTenBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",btnCallback,2,self.btnLab2,BtnStrSize)
	lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu1=CCMenu:createWithItem(lotteryTenBtn)
    lotteryMenu1:setPosition(ccp(rightPosX,btnY))
    lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu1,2)
    self.lotteryTenBtn = lotteryTenBtn

    local vo=acRefitPlanVoApi:getAcVo()
	local free=0							--是否是第一次免费
	if acRefitPlanVoApi:isToday()==true then
		free=1
	end
    if free==0 then
		goldSp1:setVisible(false)
		lotteryTenBtn:setEnabled(false)
		gemsLabel1:setString(getlocal("daily_lotto_tip_2"))
		gemsLabel1:setPosition(leftPosX-25,lbY)
	else
		goldSp1:setVisible(true)
		lotteryTenBtn:setEnabled(true)
		gemsLabel1:setString(oneGems)
		gemsLabel1:setPosition(leftPosX,lbY)
	end

	self.shenHedescLb=GetTTFLabel(self.shenheLb,25)
    self.shenHedescLb:setAnchorPoint(ccp(0.5,0))
    self.shenHedescLb:setPosition(ccp(rewardBg:getContentSize().width/2,100))
    self.shenHedescLb:setColor(G_ColorYellowPro)
    rewardBg:addChild(self.shenHedescLb)
end

function acRefitPlanDialogTab1:refresh()
	local vo=acRefitPlanVoApi:getAcVo()
	local free=0							--是否是第一次免费
	if acRefitPlanVoApi:isToday()==true then
		free=1
	end
	local leftPosX=(G_VisibleSizeWidth-60)*0.5-150
	local lbY=80

	local oneGems=acRefitPlanVoApi:getLotteryOnceCost()				--一次抽奖需要金币
	if free==0 then
		self.goldSp1:setVisible(false)
		self.lotteryTenBtn:setEnabled(false)
		self.gemsLabel1:setString(getlocal("daily_lotto_tip_2"))
		self.gemsLabel1:setPosition(leftPosX-25,lbY)
	else
		self.goldSp1:setVisible(true)
		self.lotteryTenBtn:setEnabled(true)
		self.gemsLabel1:setString(oneGems)
		self.gemsLabel1:setPosition(leftPosX,lbY)
	end

	local rate= acRefitPlanVoApi:getBigrewardsRate()
	self.rewardRateLb=tolua.cast(self.rewardRateLb,"CCLabelBMFont")
    self.rewardRateLb:setString("*"..rate)
end

function acRefitPlanDialogTab1:tick( ... )
	local today=acRefitPlanVoApi:isToday()
	if self.isToday~=today then
		self:refresh()
		self.isToday=today
	end
end

function acRefitPlanDialogTab1:showAward(item,isUnlock, bottomStr)
    if self.rewardLayer == nil then
        self.rewardLayer = CCLayer:create()
        sceneGame:addChild(self.rewardLayer,self.layerNum+1)

        local function callback()
         
        end
        local sceneSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        sceneSp:setAnchorPoint(ccp(0,0))
        sceneSp:setPosition(ccp(0,0))
        sceneSp:setTouchPriority(-(self.layerNum-1)*20-5)
        self.rewardLayer:addChild(sceneSp)
        if G_isIphone5()==true or G_isIphoneX() == true then
            sceneSp:setScaleY(1.2)
        end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bigBg=LuaCCSprite:createWithFileName("public/superEquip/superEquipGetBigBg.jpg",callback)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bigBg:setAnchorPoint(ccp(0.5,0.5))
        bigBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        self.rewardLayer:addChild(bigBg)
        local fadeTo = CCFadeTo:create(1.5, 100)
        local fadeBack = CCFadeTo:create(1.5, 255)
        local acArr = CCArray:create()
        acArr:addObject(fadeTo)
        acArr:addObject(fadeBack)
        local seq = CCSequence:create(acArr)
        bigBg:setTouchPriority(-(self.layerNum-1)*20-6)
        bigBg:runAction(CCRepeatForever:create(seq))
        
        
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGetBg.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 200))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS)
    end
    self:clearChildLayer()
    self.childLayer = CCLayer:create()
    self.rewardLayer:addChild(self.childLayer)
    self.addParticleTb = {}

    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,10)
        table.insert(self.addParticleTb,particleS)
        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS2,11)
        table.insert(self.addParticleTb,particleS2)
    end

    local function callback2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,12)
        table.insert(self.addParticleTb,particleS)
    end

    -- 抽奖的亮晶晶特效
    local function showLotteryStarParticle(parent)
        if parent then
            -- 按钮点击加粒子特效
            local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            starParticleS:setPosition(getCenterPoint(parent))
            starParticleS:setScale(1.5)
            parent:addChild(starParticleS,5)
            table.insert(self.addParticleTb,starParticleS)
        end
    end


    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent,pos,equipID,order)
        if parent then
            local equipCfg = superEquipVoApi:getEquipCfgById(equipID)
            local color = 1
            if equipCfg then
                color = equipCfg.color
            end
            local particleName = "public/superEquip/superEquipGetwhite.plist"
            if color == 2 then
                particleName = "public/superEquip/superEquipGetgreen.plist"
            elseif color == 3 then
                particleName = "public/superEquip/superEquipGetblue.plist"
            elseif color == 4 then
                particleName = "public/superEquip/superEquipGetpurple.plist"
            elseif color == 5 then
                particleName = "public/superEquip/superEquipGetyellow.plist"
            end
            local starParticleS = CCParticleSystemQuad:create(particleName)
            starParticleS:setPosition(pos)
            parent:addChild(starParticleS,order)
            table.insert(self.addParticleTb,starParticleS)
        end
    end
    
    
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    

    local acArr=CCArray:create()
    local function callback3()
        local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
        titleBg:setPosition(self.rewardLayer:getContentSize().width/2 + 20,self.rewardLayer:getContentSize().height - 120)
        self.childLayer:addChild(titleBg)

        local gsize = 30
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 16
        end

        local lb=GetTTFLabel(getlocal("superEquipLimit_tab1_get_new_title",{item.name}),gsize)
        lb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(lb)

        if bottomStr and bottomStr~="" then
	      local bottomLb = GetTTFLabel(bottomStr, 22)
	      bottomLb:setColor(G_ColorEquipBlue)
	      bottomLb:setAnchorPoint(ccp(0.5,0.5))
	      bottomLb:setPosition(ccp(titleBg:getContentSize().width*0.5,-60))
	      titleBg:addChild(bottomLb)
	    end

        local function callback31()
            local function ok( ... )
                self:disposeRewardLayer()
            end

            local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",ok,nil,getlocal("coverFleetBack"),25)
            local okBtn=CCMenu:createWithItem(okItem)
            okBtn:setTouchPriority(-(self.layerNum-1)*20-8)
            okBtn:setAnchorPoint(ccp(0.5,0.5))
            okBtn:setPosition(ccp(G_VisibleSizeWidth/2,150))
            self.childLayer:addChild(okBtn,11)
        end
        local gsize = 28
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 20
        end

        local mIcon=G_getItemIcon(item,gsize,true,self.layerNum)
        
        if mIcon then
            mIcon:setScale(0)
            mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))

            local color = G_ColorWhite
            local lb=GetTTFLabel(item.name.."x"..item.num,30)
            lb:setAnchorPoint(ccp(0.5,0))
            lb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-80)
            lb:setColor(color)
            self.childLayer:addChild(lb)

            if isUnlock==true then
                local lb2=GetTTFLabel(getlocal("activity_refitplan_ten_award_2"),30)
                lb2:setAnchorPoint(ccp(0.5,0))
                lb2:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-130)
                lb2:setColor(G_ColorYellowPro)
                self.childLayer:addChild(lb2)
            end

            self.childLayer:addChild(mIcon,21)
            local ccMoveTo = CCMoveTo:create(0.2,CCPointMake(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+50))
            local ccScaleTo = CCScaleTo:create(0.2,1.2)
            local callFunc3=CCCallFuncN:create(callback31)
            local moveAndScaleArr=CCArray:create()
            moveAndScaleArr:addObject(ccMoveTo)
            moveAndScaleArr:addObject(ccScaleTo)
            local moveAndScaleSpawn=CCSpawn:create(moveAndScaleArr)
            local function addParticle(icon)
                local tag = icon:getTag()
                showLotteryStarParticle(icon)
                showBgParticle(self.childLayer,ccp(icon:getPosition()),item.key,10+tag)
            end
            local callFunParticle = CCCallFuncN:create(addParticle)
            local iconAcArr=CCArray:create()
            iconAcArr:addObject(moveAndScaleSpawn)
            iconAcArr:addObject(callFunParticle) 
            iconAcArr:addObject(callFunc3)
            local seq=CCSequence:create(iconAcArr)
            mIcon:runAction(seq)
        end
    end
    local callFunc3=CCCallFunc:create(callback3)
    local delay = CCDelayTime:create(0.5)
    acArr:addObject(callFunc1)
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    self.rewardLayer:runAction(seq)

    -- require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    -- acMingjiangpeiyangSmallDialog:showRewardItemDialog("TankInforPanel.png",CCSizeMake(550,450),CCRect(130, 50, 1, 1),getlocal("BossBattle_lookReward"),award,false,self.layerNum+1,callFun)
end

function acRefitPlanDialogTab1:disposeRewardLayer()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")
    self:clearChildLayer()
    
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)                   
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

function acRefitPlanDialogTab1:initShenHe()
	local version = acRefitPlanVoApi:getAcVo().version
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acRefitPlanVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_refitplan_shenHeDesc",{reward.name})
        self.descStr=getlocal("sh_activity_refitplan_desc4")
        self.versionStrs=getlocal("sh_activity_refitPlanT99_Tab1_desc_v"..version,{reward.name})
        self.tabStr = {"\n",getlocal("sh_activity_refitPlanT99_Tab1_desc4"),"\n",getlocal("sh_activity_refitPlanT99_Tab1_desc3"),"\n",getlocal("sh_activity_refitPlanT99_Tab1_desc2"),"\n",getlocal("sh_activity_refitPlanT99_Tab1_desc1",{reward.name}),"\n"}
        
    else
        self.btnLab1=getlocal("active_lottery_btn1")
        self.btnLab2=getlocal("active_lottery_btn2")
        self.shenheLb=""
        self.descStr=getlocal("activity_refitplan_desc4")
        self.tabStr = {"\n",getlocal("activity_refitPlanT99_Tab1_desc3"),"\n",getlocal("activity_refitPlanT99_Tab1_desc2"),"\n",getlocal("activity_refitPlanT99_Tab1_desc1"),"\n"}
        self.versionStrs=getlocal("activity_refitPlanT99_Tab1_desc_v"..version)
    end
end

function acRefitPlanDialogTab1:clearChildLayer()
    if self.addParticleTb then
        for k,v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end 
        end
        self.addParticleTb = nil
    end
    
    if self.childLayer then
        self.childLayer:removeAllChildrenWithCleanup(true)
        self.childLayer:removeFromParentAndCleanup(true)
        self.childLayer = nil
    end
end

-- function acRefitPlanDialogTab1:initChangeEff(number1,number2)
--     self.isTouch=false
--     self.isUseAmi=true
--     self.type="rateChangeeffect"
--     local str1=tostring(number1)
--     local str2=tostring(number2)
--     --如果数字1大于数字2, 那么数字变化趋势是减少, 否则就是增加
--     if(number1>number2)then
--         self.rateChangeFlag=0
--         self.rateChangeStrlen=string.len(str1)
--     else
--         self.rateChangeFlag=1
--         self.rateChangeStrlen=string.len(str2)
--     end

--     self.rateChangeStart=number1
--     self.rateChangeEnd=number2
--     self.rateChangeStartTb={}
--     self.rateChangeEndTb={}
--     self.rateChangeTmpTb={}
--     local length=string.len(str1)
--     for i=1,length do
--         local num=tonumber(string.sub(str1,0-i,0-i))
--         table.insert(self.rateChangeStartTb,num)
--         table.insert(self.rateChangeTmpTb,num)
--     end
--     length=string.len(str2)
--     for i=1,length do
--         table.insert(self.rateChangeEndTb,tonumber(string.sub(str2,0-i,0-i)))
--     end
--     local capInSet = CCRect(20, 20, 10, 10);
--     local function nilFunc(hd,fn,idx)
--     end

--     local function onScaleShow()
--         self.fastTickIndex=0
--         --base:addNeedRefresh(self)
--     end
--     local callFunc=CCCallFunc:create(onScaleShow)
--     local scaleTo1=CCScaleTo:create(0.2, self.rewardRateLbScale+0.1);
--     local scaleTo2=CCScaleTo:create(0.1, self.rewardRateLbScale);
--     local delay=CCDelayTime:create(0.5)
--     local acArr=CCArray:create()
--     acArr:addObject(scaleTo1)
--     acArr:addObject(scaleTo2)
--     acArr:addObject(delay)
--     acArr:addObject(callFunc)
--     local seq=CCSequence:create(acArr)
--     self.rewardRateLb:runAction(seq)
-- end

function acRefitPlanDialogTab1:fastTick()
-- 	if self.fastTickIndex ~=nil then
-- 	    if(self.type=="rateChangeeffect")then
-- 	        if(self.fastTickIndex<=0)then
-- 	            local allTickEnd=true
-- 	            self.fastTickIndex=1
-- 	            if(self.rateChangeFlag==0)then
-- 	            else
-- 	                for i=1,self.rateChangeStrlen do
-- 	                    if(self.rateChangeTmpTb[i]~=self.rateChangeEndTb[i])then
-- 	                        allTickEnd=false
-- 	                        if(self.rateChangeTmpTb[i]~=nil)then
-- 	                            self.rateChangeTmpTb[i]=self.rateChangeTmpTb[i]+1
-- 	                            if(self.rateChangeTmpTb[i]>=10)then
-- 	                                self.rateChangeTmpTb[i]=0
-- 	                            end
-- 	                        end
-- 	                    end
-- 	                end
-- 	            end
-- 	            local str=table.concat(self.rateChangeTmpTb)
-- 	            if(self.rewardRateLb and self.rewardRateLb.setString)then
-- 	                self.rewardRateLb=tolua.cast(self.rewardRateLb,"CCLabelBMFont")
-- 	                self.rewardRateLb:setString("*"..string.reverse(str))
-- 	            end
-- 	            if(allTickEnd)then
-- 	            	self.rateChangeStart=nil
-- 	                self.rateChangeEnd=nil
-- 	                self.rateChangeStartTb=nil
-- 	                self.rateChangeEndTb=nil
-- 	                self.rateChangeTmpTb=nil
-- 	                self.rateChangeRollTogether=nil
-- 	                --base:removeFromNeedRefresh(self)
-- 	                self.fastTickIndex =nil
-- 	                self.rate=acRefitPlanVoApi:getBigrewardsRate()
-- 	                self:refresh()
-- 	                -- self.tv1:reloadData()
-- 	            end
-- 	        else
-- 	            self.fastTickIndex=self.fastTickIndex-1
-- 	        end
-- 	    end
-- 	end
end


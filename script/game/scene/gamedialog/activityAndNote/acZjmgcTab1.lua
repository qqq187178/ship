acZjmgcTab1={}

function acZjmgcTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
	self.fastTickIndex=nil
	return nc
end

function acZjmgcTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	
	self:initShenHe()
	self:initTitle()
	self:initMid()
	self:initEnd()
	self:refresh()
	return self.bgLayer
end

function acZjmgcTab1:initTitle()
  local addH=5
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acZjmgcVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local aid,tankId=acZjmgcVoApi:getTankId()
    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("activity_zjmgc_tab1_desc",{getlocal(tankCfg[tankId].name)}),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acZjmgcTab1:initMid()
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bkg = CCSprite:create("public/aczjmgcBkg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	bkg:setAnchorPoint(ccp(0.5,1))
	bkg:setScaleY( (G_VisibleSizeHeight-190)/bkg:getContentSize().height )
	bkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-160))
	self.bgLayer:addChild(bkg)

	local vo=acZjmgcVoApi:getAcVo()
	local tankIdStr = acZjmgcVoApi:getTankId()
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

	local shipBtn = LuaCCSprite:createWithSpriteFrameName("acdsvr_boat_btn1.png",touchaTank)
    shipBtn:setAnchorPoint(ccp(1,0.5))
    shipBtn:setTouchPriority(-(self.layerNum-1)*20-3);
    shipBtn:setPosition(G_VisibleSizeWidth-30, 230)
    self.bgLayer:addChild(shipBtn)

    local boatx=360
    local boatAddy=60
    if G_isIphone5()==false and G_isIphoneX()==false then
    	boatx=320
    	boatAddy=0
    end

	local plb=GetTTFLabel(getlocal("activity_zjmgc_tab1_lb4",{vo.powerNum,vo.scoreNeed}),22)
	plb:setAnchorPoint(ccp(0,0))
	plb:setPosition(30, boatx+150+boatAddy)
	self.bgLayer:addChild(plb)
	self.plb=plb

    local spIdx=acZjmgcVoApi:getTankType()
    local boatSp1 = CCSprite:createWithSpriteFrameName("aczjmgc_boat"..spIdx.."_1.png");
	boatSp1:setAnchorPoint(ccp(0,0));
	boatSp1:setPosition(G_VisibleSizeWidth*0.5-boatSp1:getContentSize().width*0.5,boatx+boatAddy)
	self.bgLayer:addChild(boatSp1)
	self.boatSp1=boatSp1

	local nodeW=boatSp1:getContentSize().width
    local nodeH=boatSp1:getContentSize().height
	local boatSp2 = CCSprite:createWithSpriteFrameName("aczjmgc_boat"..spIdx.."_2.png");
	boatSp2:setAnchorPoint(ccp(0,0));

	-- local idxSp = CCSprite:createWithSpriteFrameName("aczjmgc_idxBkg.png");
	-- idxSp:setAnchorPoint(ccp(0.5,0));
	-- self.bgLayer:addChild(idxSp,12)
	-- self.idxSp=idxSp

	local tlb=GetTTFLabelWrap("",22,CCSizeMake(G_VisibleSizeWidth-60-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	tlb:setAnchorPoint(ccp(0.5,0))
	tlb:setPosition(G_VisibleSizeWidth*0.5,boatx-30)
	self.bgLayer:addChild(tlb)
	self.tlb=tlb

	local btnSp = CCSprite:createWithSpriteFrameName("aczjmgc_lab_bkg.png");
	btnSp:setAnchorPoint(ccp(0.5,0.5));
	btnSp:setPosition(G_VisibleSizeWidth*0.5,boatx-90)
	self.bgLayer:addChild(btnSp)

	local fsz=25
	if G_isLongLanguage()==true then
		fsz=20
	end
	local lb=GetTTFLabelWrap(getlocal(""),fsz,CCSizeMake(btnSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb:setPosition(ccp(btnSp:getContentSize().width*0.5,btnSp:getContentSize().height*0.5))
    lb:setAnchorPoint(ccp(0.5,0.5))
    lb:setColor(G_ColorYellowPro)
    btnSp:addChild(lb)
    self.lb=lb

    local clipper=CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setContentSize(CCSizeMake(nodeW,nodeH))
    clipper:setPosition(ccp(boatSp1:getPositionX(),boatSp1:getPositionY()))

    clipper:addChild(boatSp2)

    self.stencil=CCDrawNode:getAPolygon(CCSizeMake(nodeW,nodeH),1,1)
    self.stencil:setAnchorPoint(ccp(0,0))
    clipper:setStencil(self.stencil)
    clipper:setInverted(false)
    self.bgLayer:addChild(clipper,6)

    local particleS = CCParticleSystemQuad:create("public/pointt.plist")
    particleS:setPositionType(kCCPositionTypeFree)
    particleS:setAnchorPoint(ccp(0.5,0.5))
    particleS:setPosition(ccp(G_VisibleSizeWidth*0.5,boatSp1:getPositionY()+boatSp1:getContentSize().height*0.5))
    self.bgLayer:addChild(particleS,22)

  	self.showList=FormatItem(vo.showList,nil,true)
end

function acZjmgcTab1:initEnd()
	local addy=0
	if G_isIphone5()==true or G_isIphoneX()==true then
		addy=20
	end

	local vo=acZjmgcVoApi:getAcVo() 

	-- 添加抽奖记录
    local function callback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("acdsvr_history.png","acdsvr_history.png","acdsvr_history.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(30,200+addy))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabel(getlocal("activity_customLottery_RewardRecode"),25)
    lastLb2:setAnchorPoint(ccp(0.5,0))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5,heroMenu:getPositionY()-20))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))

	local rewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(40, 40, 1, 1),function()end)
	rewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,188))
	rewardBg:ignoreAnchorPointForPosition(false)
	rewardBg:setAnchorPoint(ccp(0.5,0))
	rewardBg:setIsSallow(false)
	rewardBg:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(rewardBg)
	rewardBg:setPosition(ccp(G_VisibleSizeWidth*0.5,30))
	rewardBg:setOpacity(0)

	local oneGems=vo.cost1				--一次抽奖需要金币
	local tenGems=vo.cost2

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

		    local vo=acZjmgcVoApi:getAcVo()
			local free=0							--是否是第一次免费
			if acZjmgcVoApi:isToday()==true then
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
			
			self.lotteryTenBtn:setEnabled(false)
		    self.lotteryOneBtn:setEnabled(false)
			local function lotteryCallback(fn,data)
		        local ret,sData=base:checkServerData(data)
		        if ret==true then
		        	if sData.data==nil then
		        		do return end
		        	end
		        	
		        	local vo=acZjmgcVoApi:getAcVo()
		        	if tag==1 then
		        		if acZjmgcVoApi:isFree()==false then
		            		playerVoApi:setValue("gems",playerVoApi:getGems()-oneGems)
		            	end
		            elseif tag==2 then
						playerVoApi:setValue("gems",playerVoApi:getGems()-tenGems)
					end

					--刷新活动数据
		        	local tipStr=""
		        	local getTank1=false
		        	local getTank2=false
		        	if sData.data.reward then
		        		if acZjmgcVoApi:isFree() then      
		                    local vo=acZjmgcVoApi:getAcVo()
		                    if vo and vo.t then
		                        vo.t=G_getWeeTs(base.serverTime)
		                    end
		                end

	                    local getTb={}
	                    if base.harmonyversion==1 and sData.data.zjmgc and sData.data.zjmgc.hReward then
	                        local rd=FormatItem(sData.data.zjmgc.hReward[1])[1]
	                        table.insert(getTb,{award=rd})
	                    end

	                    if sData.data.power then
	                    	local rdnl=FormatItem( {zjmgc={a1=sData.data.power}} )[1]
	                    	table.insert(getTb,{award=rdnl})
	                    end

	                    for k,v in pairs(sData.data.reward) do
	                    	table.insert(getTb,{award=FormatItem(v)[1]})
						end

						for m,n in pairs(getTb) do
							local awd=n.award
							G_addPlayerAward(awd.type,awd.key,awd.id,awd.num)
						end
	                    -- G_showRewardTip(getTb,true,nil,nil,false)
	                    acZjmgcVoApi:updateData(sData.data.zjmgc)
	                    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
						acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),getTb,nil,true,self.layerNum+1,nil,true,true,nil,true)
						self:refresh()
	                    
	                    
					end
				else
					self:refresh()
		        end
			end
			local isFree=0
			if acZjmgcVoApi:isFree() then
				isFree=1
			end
		    -- socketHelper:zjmgc_lottery(isFree,num,lotteryCallback)
		-- end

		local pzFrameName="aczjmgc_eff1.png" --loading动画
	    local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
	    metalSp:setAnchorPoint(ccp(0.5,0.5))
	    metalSp:setScale(2)
	    local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
        metalSp:setBlendFunc(blendFunc)
		metalSp:setPosition(ccp(G_VisibleSizeWidth*0.5,self.boatSp1:getPositionY()+self.boatSp1:getContentSize().height*0.5))
	    local pzArr=CCArray:create()
	    for kk=1,13 do
	        local nameStr="aczjmgc_eff"..kk..".png"
	        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
	        pzArr:addObject(frame)
	    end
	    local animation=CCAnimation:createWithSpriteFrames(pzArr)
	    animation:setDelayPerUnit(0.1)
	    local animate=CCAnimate:create(animation)
	    self.bgLayer:addChild(metalSp,30)
	    local function removePzSp()
            metalSp:removeFromParentAndCleanup(true)
            socketHelper:zjmgc_lottery(isFree,num,lotteryCallback)
        end
        local  animEnd=CCCallFuncN:create(removePzSp)
        local  pzSeq=CCSequence:createWithTwoActions(animate,animEnd)
        metalSp:runAction(pzSeq)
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
	local lotteryOneBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnCallback,1,self.btnLab1,BtnStrSize)
	lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu=CCMenu:createWithItem(lotteryOneBtn)
    lotteryMenu:setPosition(ccp(leftPosX,btnY))
    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu,2)
    self.lotteryOneBtn=lotteryOneBtn

	local lotteryTenBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnCallback,2,self.btnLab2,BtnStrSize)
	lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu1=CCMenu:createWithItem(lotteryTenBtn)
    lotteryMenu1:setPosition(ccp(rightPosX,btnY))
    lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu1,2)
    self.lotteryTenBtn = lotteryTenBtn

    if acZjmgcVoApi:isFree() then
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
    self.shenHedescLb:setPosition(ccp(rewardBg:getContentSize().width/2,110))
    self.shenHedescLb:setColor(G_ColorYellowPro)
    rewardBg:addChild(self.shenHedescLb)

    local lineSp=CCSprite:createWithSpriteFrameName("aczjmgc_line.png")
	lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(ccp(G_VisibleSizeWidth*0.5,130))
    self.bgLayer:addChild(lineSp)

    local awardLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),25)
    awardLb:setAnchorPoint(ccp(0.5,1))
    awardLb:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-330))
    awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb,2)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-70,100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(35,awardLb:getPositionY()-130))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,150))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(self.tv:getPositionX()-5,self.tv:getPositionY()))
    self.bgLayer:addChild(backSprie)

end

function acZjmgcTab1:refresh()
	local vo=acZjmgcVoApi:getAcVo()
	local leftPosX=(G_VisibleSizeWidth-60)*0.5-150
	local lbY=80

	self.lotteryTenBtn:setEnabled(true)
    self.lotteryOneBtn:setEnabled(true)
	local oneGems=vo.cost1
	if acZjmgcVoApi:isFree() then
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

	self.lb:setString(getlocal("activity_zjmgc_tab1_lb2",{vo.times}))
	local scale=vo.powerNum/vo.scoreNeed
	-- print("pro.......",scale,vo.powerNum,vo.scoreNeed)
    self.stencil:setScaleX(scale)
    -- self.idxSp:setPosition(self.boatSp1:getPositionX()+self.boatSp1:getContentSize().width*scale,self.boatSp1:getPositionY()-20)

    self.plb:setString( getlocal("activity_zjmgc_tab1_lb4",{vo.powerNum,vo.scoreNeed}) )
    local tanName,tankNum=acZjmgcVoApi:getBigAward()
    self.tlb:setString( getlocal("activity_zjmgc_tab1_lb5",{getlocal(tanName),tankNum}) )
end

function acZjmgcTab1:initShenHe()
	local version = acZjmgcVoApi:getAcVo().version
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acZjmgcVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_ac_zjmgc_shenHeDesc",{reward.name})
        self.tabStr = {"\n",getlocal("sh_ac_zjmgc_notice5"),"\n",getlocal("sh_ac_zjmgc_notice4"),"\n",getlocal("sh_ac_zjmgc_notice3",{reward.name}),"\n",getlocal("sh_ac_zjmgc_notice2",{reward.name}),"\n",getlocal("sh_ac_zjmgc_notice1"),"\n"}
        
    else
        self.btnLab1=getlocal("active_lottery_btn1")
        self.btnLab2=getlocal("active_lottery_btn2")
        self.shenheLb=""
        self.tabStr = {"\n",getlocal("activity_zjmgc_info4"),"\n",getlocal("activity_zjmgc_info3"),"\n",getlocal("activity_zjmgc_info2"),"\n",getlocal("activity_zjmgc_info1"),"\n"}
        
    end
end


function acZjmgcTab1:eventHandler(handler,fn,idx,cel)
  self.cellHeght = 95
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.showList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.cellHeght+5,self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acZjmgcVoApi:getAcVo()
    local flashNum=vo.flickTb[idx+1]
    local award = self.showList[idx+1]
    local icon,iconScale
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,80,true,self.layerNum,checkTvScroll,self.tv)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,10)
    cell:addChild(icon)
    G_addRectFlicker2(icon,1/iconScale,1/iconScale,flashNum,"b",nil,10)

    local numLabel=GetTTFLabel("x"..award.num,25)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(icon:getContentSize().width-10,-5)
    icon:addChild(numLabel,1)
    numLabel:setScale(1/iconScale)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acZjmgcTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[3] and v[3]==1 then
                    desc=self.btnLab1
                  else
                    desc=self.btnLab2
                  end
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                end
                  for m,n in pairs(v[2]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:zjmgc_getReportLog(callback)
end


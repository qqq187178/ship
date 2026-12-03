acDiancitankeTab1 = {}

function acDiancitankeTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isMulc=false -- 是否勾选10倍收益
	self.isToday=true
	self.lastScore=0
	self.state = 0
	self.tag=1
	return nc
end

function acDiancitankeTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self:initShenHe()
	self:initLayer()
	self:updataShenHe()
	return self.bgLayer
end

function acDiancitankeTab1:initLayer()

	self.lastScore=acDiancitankeVoApi:getScore()
	local function touchDialog()
		if self.state == 1 then
			PlayEffect(audioCfg.mouseClick)
			self.state = 2
		end
	end
	self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
	self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	self.touchDialogBg:setContentSize(rect)
	self.touchDialogBg:setOpacity(0)
	self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
	self.touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
	self.bgLayer:addChild(self.touchDialogBg,1)

	local h = self.bgLayer:getContentSize().height-160
	local acLabel = GetTTFLabel(getlocal("activity_timeLabel") .. ": ",25)
	acLabel:setAnchorPoint(ccp(0.5,1))
	acLabel:setColor(G_ColorGreen)
	acLabel:setColor(G_ColorYellowPro)
	self.bgLayer:addChild(acLabel,1)

	local acVo = acDiancitankeVoApi:getAcVo()
	local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
	local messageLabel=GetTTFLabel(timeStr,25)
	messageLabel:setAnchorPoint(ccp(0,0.5))
	messageLabel:setPosition(ccp(acLabel:getContentSize().width, acLabel:getContentSize().height/2))
	acLabel:addChild(messageLabel,3)
	acLabel:setPosition(ccp(G_VisibleSizeWidth/2-messageLabel:getContentSize().width/2, h))

	local function touchI()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		local tabColor ={nil,nil,nil,G_ColorRed,nil,nil};
		local td=smallDialog:new()
		
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,tabColor,nil,nil,true)
		sceneGame:addChild(dialog,self.layerNum+1)
	end
	local menuItem1 = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touchI,0,nil,25)
    local menu1 = CCMenu:createWithItem(menuItem1);
    menu1:setPosition(ccp(560,h-60));
    menu1:setTouchPriority(-(self.layerNum-1)*20-4);
    self.bgLayer:addChild(menu1,3);

    -- acDctk_Dial.png
    local biaoPanSp = CCSprite:createWithSpriteFrameName("acDctk_Dial.png")
    self.bgLayer:addChild(biaoPanSp)

    h=h-biaoPanSp:getContentSize().height/2-50
    biaoPanSp:setPosition(self.bgLayer:getContentSize().width/2, h)

    local function touchShouFei(tag,object)
    	if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cost = acDiancitankeVoApi:getCost(tag,self.isMulc)
        local free = acDiancitankeVoApi:canReward()
        if free then
        	cost=0
        end
		if playerVoApi:getGems()<cost then
			GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
			return
		end
		self:clearMengSp()
		self.lastScore=acDiancitankeVoApi:getScore()
		local function callBack(fn,data)
			 local ret,sData = base:checkServerData(data)
			 if ret==true then
			 	playerVoApi:setGems(playerVoApi:getGems()-cost)
			 	self.tag=tag
			 	if free then
					acDiancitankeVoApi:setLastTime(sData.ts)
			        self.isToday=true
			        self:refresh()
				end
				if sData and sData.data and sData.data.diancitanke then
					acDiancitankeVoApi:setScore(sData.data.diancitanke.n)
				end

				self.bottomStr=""
                if base.harmonyversion==1 and sData.data.diancitanke and sData.data.diancitanke.hReward then
                    local rd=FormatItem(sData.data.diancitanke.hReward[1])[1]
                    G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    self.bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
                end
				
				self:startPalyAnimation()
				self:getRunAction(tag)
				self:setMengSp(tag)
			 end
		end
		socketHelper:acDiancitankeChoujiang(self.isMulc,tag,free,callBack)

    end
    local sx = 120
    local sx2 = sx + 165
    local sx3 = sx2 + 165
    local sy = 45
    local shouFeiH = 50
    local shouFeiItem1 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touchShouFei,1,nil,25)
    local shouFeiMenu1 = CCMenu:createWithItem(shouFeiItem1);
    shouFeiMenu1:setPosition(ccp(sx,sy+self.kh2-self.kh));
    shouFeiMenu1:setTouchPriority(-(self.layerNum-1)*20-4);
    shouFeiItem1:setScale(0.6);
    biaoPanSp:addChild(shouFeiMenu1,3);

    local px = biaoPanSp:getContentSize().width*0.5;
    local py = biaoPanSp:getContentSize().height*0.5 - 50;
    local p = CCParticleSystemQuad:create("public/halfcircle.plist")
	p.positionType = kCCPositionTypeFree
	p:setPosition(ccp(px,py))
	biaoPanSp:addChild(p)

    local shouFeiItem2 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touchShouFei,2,nil,25)
    local shouFeiMenu2 = CCMenu:createWithItem(shouFeiItem2);
    shouFeiMenu2:setPosition(ccp(sx2,sy+self.kh2-self.kh));
    shouFeiMenu2:setTouchPriority(-(self.layerNum-1)*20-4);
    shouFeiItem2:setScale(0.6);
    biaoPanSp:addChild(shouFeiMenu2,3);
    self.shouFeiItem2=shouFeiItem2

    local shouFeiItem3 = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touchShouFei,3,nil,25)
    local shouFeiMenu3 = CCMenu:createWithItem(shouFeiItem3);
    shouFeiMenu3:setPosition(ccp(sx3,sy+self.kh2-self.kh));
    shouFeiMenu3:setTouchPriority(-(self.layerNum-1)*20-4);
    shouFeiItem3:setScale(0.6);
    biaoPanSp:addChild(shouFeiMenu3,3)
    self.shouFeiItem3=shouFeiItem3

    self.shenHedescLb=GetTTFLabel(self.shenheLb,22)
    self.shenHedescLb:setAnchorPoint(ccp(0.5,0))
    self.shenHedescLb:setPosition(ccp(biaoPanSp:getContentSize().width*0.5,sy-30))
    self.shenHedescLb:setColor(G_ColorYellowPro)
    biaoPanSp:addChild(self.shenHedescLb)

     -- 添加指针刻度
    local rangeTb = acDiancitankeVoApi:getRange()
    self.rangeTb=rangeTb
    self.MaxRange = rangeTb[4]
    for i=1,4 do
    	local keduLb = GetTTFLabel(rangeTb[i],25)
    	biaoPanSp:addChild(keduLb)
    	if i==1 then
    		keduLb:setPosition(130, 160)
		elseif i==2 then
			keduLb:setPosition(210, 280)
		elseif i==3 then
			keduLb:setPosition(370, 280)
		else
			keduLb:setPosition(430, 160)
    	end
    end

    -- 添加三个波动范围
    sy = sy + 40
    local addValTb = acDiancitankeVoApi:getAddval()
    self.addValSmall = addValTb[1][2]
    self.addValMid = addValTb[2][2]
    self.addValBig = addValTb[3][2]
    for i=1,3 do
    	local rangeLb = GetTTFLabel(self.addStr..addValTb[i][1] .. "-" .. addValTb[i][2],20)
    	biaoPanSp:addChild(rangeLb)
    	if i==1 then
    		rangeLb:setPosition(sx, sy+self.kh)
		elseif i==2 then
			rangeLb:setPosition(sx2, sy+self.kh)
		elseif i==3 then
			rangeLb:setPosition(sx3, sy+self.kh)
    	end
    end


    -- acDctk_Pointer
    local zhizhenSp = CCSprite:createWithSpriteFrameName("acDctk_Pointer2.png")
    zhizhenSp:setAnchorPoint(ccp(11/23,14/191))
    zhizhenSp:setPosition(biaoPanSp:getContentSize().width/2+2, 156)
    biaoPanSp:addChild(zhizhenSp)
    zhizhenSp:setScale(0.95)
    zhizhenSp:setRotation(-90)
    self.zhizhenSp=zhizhenSp

    local zhizhenSp2 = CCSprite:createWithSpriteFrameName("acDctk_Pointer.png")
    zhizhenSp2:setAnchorPoint(ccp(11/23,14/191))
    zhizhenSp2:setPosition(biaoPanSp:getContentSize().width/2+2, 156)
    biaoPanSp:addChild(zhizhenSp2)
    zhizhenSp2:setScale(0.95)
    zhizhenSp2:setRotation(-90)
    self.zhizhenSp2=zhizhenSp2

    self:setRotation(acDiancitankeVoApi:getScore())

    local smallBiaopanSp = CCSprite:createWithSpriteFrameName("acDctk_biaopan.png")
    smallBiaopanSp:setPosition(biaoPanSp:getContentSize().width/2+1, 170)
    smallBiaopanSp:setScale(0.95)
    biaoPanSp:addChild(smallBiaopanSp)

    -- smallBiaopanSp
    local myScore = 0
    if self.lastScore then
    	myScore= self.lastScore
    end
    local numLb = GetTTFLabel(myScore,25)
    smallBiaopanSp:addChild(numLb)
    numLb:setPosition(smallBiaopanSp:getContentSize().width/2, smallBiaopanSp:getContentSize().height/2)
    self.numLb=numLb

    sy = sy + 28
    AddProgramTimer(biaoPanSp,ccp(sx,sy),101,12,nil,"acDctk_di.png","acDctk_yellow.png",131,1,1)
    self.timerSprite1 = biaoPanSp:getChildByTag(101)
    self.timerSprite1=tolua.cast(self.timerSprite1,"CCProgressTimer")
    self.timerSprite1:setPercentage(0)
    self.timerSpp1=biaoPanSp:getChildByTag(131)

    AddProgramTimer(biaoPanSp,ccp(sx2,sy),103,12,nil,"acDctk_di.png","acDctk_cheng.png",132,1,1)
    self.timerSprite2 = biaoPanSp:getChildByTag(103)
    self.timerSprite2=tolua.cast(self.timerSprite2,"CCProgressTimer")
    self.timerSprite2:setPercentage(0)
    self.timerSpp2=biaoPanSp:getChildByTag(132)

    AddProgramTimer(biaoPanSp,ccp(sx3,sy),104,12,nil,"acDctk_di.png","acDctk_red.png",133,1,1)
    self.timerSprite3 = biaoPanSp:getChildByTag(104)
    self.timerSprite3=tolua.cast(self.timerSprite3,"CCProgressTimer")
    self.timerSprite3:setPercentage(0)
    self.timerSpp3=biaoPanSp:getChildByTag(133)

    for i=1,3 do
    	local item
    	if i==1 then
    		item=shouFeiItem1
		elseif i==2 then
    		item=shouFeiItem2
    	else
    		item=shouFeiItem3
		end
    	local gemIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
		gemIcon:setAnchorPoint(ccp(0.5,0.5))
		gemIcon:setPosition(ccp(item:getContentSize().width/2-25, item:getContentSize().height/2+self.kh2))
		item:addChild(gemIcon)
		gemIcon:setScale(1.2)

		-- self.isMulc=true
		local cost = acDiancitankeVoApi:getCost(i,self.isMulc)
		local costLb = GetTTFLabel(cost, 28)
		costLb:setAnchorPoint(ccp(0.5,0.5))
		costLb:setPosition(ccp(item:getContentSize().width/2+20, item:getContentSize().height/2+self.kh2))
		item:addChild(costLb)
		costLb:setScale(1.2)

		if self.isShenHe==true then
			local buyLab = GetTTFLabel(getlocal("sh_active_diancitanke_buyLab"), 28)
			buyLab:setAnchorPoint(ccp(0.5,0.5))
			buyLab:setPosition(ccp(item:getContentSize().width/2, item:getContentSize().height/2))
			item:addChild(buyLab)
			buyLab:setScale(1.2)
		end

		if i==1 then
			self.costLb1=costLb
			self.gemIcon=gemIcon
		elseif i==2 then
			self.costLb2=costLb
		else
			self.costLb3=costLb
		end

    end


    -- 添加奖励图片
    self.reward = {}
    local reward = acDiancitankeVoApi:getReward()
    for i=1,SizeOfTable(reward) do
    	local item = FormatItem(reward[i])
    	self.reward[i]=item[1]
    end

    for i=1,SizeOfTable(reward) do
    	if self.reward[i] ~= nil then
    		local callback = nil
	    	local isShowInfo=true
	    	if self.reward[i].type=="o" then
	    		local function touchTankInfo()
	    			local tankId = tonumber(RemoveFirstChar(self.reward[i].key))
	    			require "luascript/script/componet/tankInfoDialog"
			        tankInfoDialog:create(nil,tankId,self.layerNum+1)
			    end
	    		callback=touchTankInfo
	    		isShowInfo=false
			else
				local function touchInfo()
	    			propInfoDialog:create(sceneGame,self.reward[i],self.layerNum+1,nil,nil,
	    				nil,nil,nil,nil,true)
			    end
			    callback=touchInfo
			    isShowInfo=false
	    	end
	    	local sp,iconScale = G_getItemIcon(self.reward[i],80,isShowInfo,self.layerNum,callback,nil)
	        sp:setTouchPriority(-(self.layerNum-1)*20-5)
	    	-- local sp = CCSprite:createWithSpriteFrameName(self.reward[i].pic)
	    	biaoPanSp:addChild(sp)
	    	-- sp:setScale(0.8)
	    	if i==1 then
	    		sp:setPosition(50, 190)
			elseif i==2 then
				sp:setPosition(150, 365)
			elseif i==3 then
				sp:setPosition(420, 365)
			else
				sp:setPosition(520, 190)
	    	end
    	end
    end

    local function touchHander()

	end

	local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touchHander)
	backSprie:setAnchorPoint(ccp(0.5,0))
	backSprie:setContentSize(CCSize(self.bgLayer:getContentSize().width-60,G_VisibleSizeHeight - 650))
	backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,20))
	self.bgLayer:addChild(backSprie)

	if(G_isIphone5() == true or G_isIphoneX() == true)then
		acLabel:setPositionY(acLabel:getPositionY()-10)
		menu1:setPositionY(menu1:getPositionY()-30)
		biaoPanSp:setPositionY(biaoPanSp:getPositionY()-40)
		backSprie:setContentSize(CCSize(self.bgLayer:getContentSize().width-60,G_VisibleSizeHeight - 750))
	end

	local function touchMulItem()
	  	if G_checkClickEnable()==false then
	        do
	            return
	        end
	    else
	        base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
	    end

	    PlayEffect(audioCfg.mouseClick)
	    if acDiancitankeVoApi:canReward() == true then
	    	-- 加提示文字
	    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("isfree"),30)
	    	return
	    end

	    if self.isMulc == false then
	    	self.isMulc = true
	    	self.mulSp:setVisible(true)

	    else
	    	self.isMulc = false
	    	self.mulSp:setVisible(false)
	    end
	    self:refreshCost()
	end

	local bgSp = GetButtonItem("LegionCheckBtnUn.png","LegionCheckBtnUn.png","LegionCheckBtnUn.png",touchMulItem,5,nil)
	bgSp:setAnchorPoint(ccp(0,0.5))
	self.selectBtn=CCMenu:createWithItem(bgSp)
	self.selectBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	backSprie:addChild(self.selectBtn)


	-- 选中状态
	self.mulSp=CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
	self.mulSp:setAnchorPoint(ccp(0,0.5))
	backSprie:addChild(self.mulSp)
	self.mulSp:setVisible(false)

	-- t10144_1.png
	local _,tankId = acDiancitankeVoApi:getTankID()
	-- local tankStr = "t" .. tankId .. "_3.png"
	local tankStr = tankCfg[tankId].iconBig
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
	local tankSp = LuaCCSprite:createWithSpriteFrameName(tankStr,touchaTank)
	tankSp:setAnchorPoint(ccp(0.5,0.5))
	tankSp:setScale(0.8)
	tankSp:setTouchPriority(-(self.layerNum-1)*20-4)
	tankSp:setPosition(backSprie:getContentSize().width-200,backSprie:getContentSize().height/2+20)
	backSprie:addChild(tankSp,2)
	-- tankSp:setVisible(false)

	local function nilFun()
	end
	local tankSp = LuaCCSprite:createWithSpriteFrameName("ship_bkg.png",nilFun)
	tankSp:setAnchorPoint(ccp(1,0.5))
	-- tankSp:setScale(1.8)
	-- tankSp:setTouchPriority(-(self.layerNum-1)*20-4)
	tankSp:setPosition(backSprie:getContentSize().width-20,backSprie:getContentSize().height/2+20)
	backSprie:addChild(tankSp,1)

	local attack,life,accurate,avoid,critical,decritical,armor,penetrate,critDmg,decritDmg,baseAttackAdd,baseLifeAdd=tankVoApi:getTankAddProperty(tankId);
    local baseAttack=tonumber(tankCfg[tankId].attack)+baseAttackAdd
    local baseLife=tonumber(tankCfg[tankId].life)+baseLifeAdd

	local typeStr = "pro_ship_attacktype_"..tankCfg[tankId].attackNum

	local startY=backSprie:getContentSize().height/2 + 30
	local addH=10
	if(G_isIphone5() == true or G_isIphoneX() == true )then
		addH = 25
	end

	local scale = 0.7
	local starX=30
	local addIconW=80
	local addIconH=70

	local mulX = 110
	local mulY = 30
	self.selectBtn:setPosition(mulX-80,mulY)
	self.mulSp:setPosition(mulX-80,mulY)

	mulX = mulX + bgSp:getContentSize().width + 10
	local widthSize = G_VisibleSizeWidth - mulX-10
	local PosW = mulX-80
	if G_getCurChoseLanguage() =="ar" then
		widthSize =mulX+10
		PosW =mulX-150
	end

	local gsize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        gsize = 20
    end
	self.mulDesc=GetTTFLabelWrap(getlocal("activity_diancitanke_2tencostdes"),gsize,CCSizeMake(widthSize,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	self.mulDesc:setAnchorPoint(ccp(0,0.5))
	self.mulDesc:setPosition(PosW,mulY)
	backSprie:addChild(self.mulDesc)

	local sx = 100
	local dtSize=20
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
    	sx = 20
    	dtSize=18
    end

	local arrowX = sx
	local arrowY = biaoPanSp:getPositionY() - 210
	if(G_isIphone5() == true or G_isIphoneX() == true)then
		arrowY = biaoPanSp:getPositionY() - 240
	end
	local leftArrow = CCSprite:createWithSpriteFrameName("jiantou_left.png");
	leftArrow:setAnchorPoint(ccp(0,0.5));
	leftArrow:setPosition(ccp(arrowX,arrowY))
	self.bgLayer:addChild(leftArrow,2)

	arrowX = arrowX + leftArrow:getContentSize().width + 10
	local leftArrowLab=GetTTFLabel(getlocal('activity_diancitanke_arrowLeftLab'),dtSize)
	leftArrowLab:setAnchorPoint(ccp(0,0.5))
	leftArrowLab:setPosition(ccp(arrowX,arrowY))
	self.bgLayer:addChild(leftArrowLab)

	arrowX = arrowX + leftArrowLab:getContentSize().width + 30
	local rightArrow = CCSprite:createWithSpriteFrameName("jiantou_right.png");
	rightArrow:setAnchorPoint(ccp(0,0.5));
	rightArrow:setPosition(ccp(arrowX,arrowY))
	self.bgLayer:addChild(rightArrow,2)

	arrowX = arrowX + rightArrow:getContentSize().width + 10
	local rightArrowLb=GetTTFLabel(getlocal('activity_diancitanke_arrowRightLab'),dtSize)
	rightArrowLb:setAnchorPoint(ccp(0,0.5))
	rightArrowLb:setPosition(ccp(arrowX,arrowY))
	self.bgLayer:addChild(rightArrowLb)

	local attackTypeSp = CCSprite:createWithSpriteFrameName(typeStr..".png");
	attackTypeSp:setAnchorPoint(ccp(0,0.5));
	attackTypeSp:setPosition(ccp(starX,startY+addIconH+addH))
	attackTypeSp:setScale(scale)
	backSprie:addChild(attackTypeSp,2)

	starX=starX+addIconW
	local attTypeLb=GetTTFLabelWrap(getlocal(typeStr),20,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	attTypeLb:setAnchorPoint(ccp(0,0.5))
	attTypeLb:setPosition(ccp(starX,startY+addIconH+addH))
	backSprie:addChild(attTypeLb)

    -- 攻击
    starX=30
    local attackSp = CCSprite:createWithSpriteFrameName("pro_ship_attack.png");
	attackSp:setAnchorPoint(ccp(0,0.5));
	attackSp:setPosition(ccp(starX,startY))
	attackSp:setScale(scale)
	backSprie:addChild(attackSp,2)

	starX=starX+addIconW
	local attLb=GetTTFLabel(tankCfg[tankId].attack,20)
	attLb:setAnchorPoint(ccp(0,0.5))
	attLb:setPosition(ccp(starX,startY))
	backSprie:addChild(attLb)

	-- -- 生命
	starX=30
	local lifeSp = CCSprite:createWithSpriteFrameName("pro_ship_life.png");
	lifeSp:setAnchorPoint(ccp(0,0.5))
	lifeSp:setPosition(ccp(starX,startY-(addIconH+addH)))
	lifeSp:setScale(scale)
	backSprie:addChild(lifeSp,2)

	starX=starX+addIconW
	local lifeLb=GetTTFLabel(tankCfg[tankId].life,20)
	lifeLb:setAnchorPoint(ccp(0,0.5))
	lifeLb:setPosition(ccp(starX,startY-(addIconH+addH)))
	backSprie:addChild(lifeLb)

	self:refresh()

	--播放动画按钮 first
	local function touchAction(tag,object )
		self:showBattle()
	end 
	local actionTouchFir = GetButtonItem("diancitanke_fightPlayBtn_down.png","diancitanke_fightPlayBtn.png","diancitanke_fightPlayBtn_down.png",touchAction,nil,nil,0)
	actionTouchFir:setAnchorPoint(ccp(1,0))
	local actionTouchFirMenu = CCMenu:createWithItem(actionTouchFir)
	actionTouchFirMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	actionTouchFirMenu:setPosition(ccp(backSprie:getContentSize().width-20,10))
	backSprie:addChild(actionTouchFirMenu)
    

end

function acDiancitankeTab1:showBattle()
	local battleStr=acDiancitankeVoApi:returnTankData()
print("battleStr...",battleStr)
	local report=G_Json.decode(battleStr)
	local isAttacker=true
	local data={data={report=report},isAttacker=isAttacker,isReport=true}
	battleScene:initData(data)
end

-- 刷新金币显示
function acDiancitankeTab1:refresh()
	local isCanReward = acDiancitankeVoApi:canReward()
	self:refreshCost()
	if isCanReward then
		self.shouFeiItem2:setEnabled(false)
		self.shouFeiItem3:setEnabled(false)
		self.costLb1:setString(getlocal("daily_lotto_tip_2"))
		local costLbWidthPos = 20
		if G_getCurChoseLanguage() =="ru" then
			self.costLb1:setFontSize(19)
			costLbWidthPos=40
		end
		self.costLb1:setPositionX(self.costLb2:getPositionX()-costLbWidthPos)
		self.gemIcon:setVisible(false)
	else
		self.shouFeiItem2:setEnabled(true)
		self.shouFeiItem3:setEnabled(true)
		self.costLb1:setPositionX(self.costLb2:getPositionX())
		self.costLb1:setVisible(true)
		self.costLb1:setFontSize(28)
		self.gemIcon:setVisible(true)
	end
end

-- 刷新金币
function acDiancitankeTab1:refreshCost()
	local cost1 = acDiancitankeVoApi:getCost(1,self.isMulc)
	local cost2 = acDiancitankeVoApi:getCost(2,self.isMulc)
	local cost3 = acDiancitankeVoApi:getCost(3,self.isMulc)
	self.costLb1:setString(cost1)
	self.costLb2:setString(cost2)
	self.costLb3:setString(cost3)
end

-- 刷新十倍模式
function acDiancitankeTab1:refreshNb()
	self.isMulc=false
	self.mulSp:setVisible(false)

end

function acDiancitankeTab1:tick()
	if acDiancitankeVoApi:isToday()==false and self.isToday==true then
	    self.isToday=false
	    self:refreshNb()
	  	self:refresh()
	  	self:clearMengSp()
	end
end

function acDiancitankeTab1:fastTick()
	if self.state == 2 then
		self.zhizhenSp:stopAllActions()
		self.zhizhenSp2:stopAllActions()
		self:setRotation(acDiancitankeVoApi:getScore())
		self:stopPlayAnimation()
	end
end

function acDiancitankeTab1:startPalyAnimation()
	self.state = 1
	self.touchDialogBg:setIsSallow(true) -- 防止事件透下去
	
end

function acDiancitankeTab1:stopPlayAnimation()
	self.state = 0
	self:aftetGetReward()
	self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
end

function acDiancitankeTab1:aftetGetReward()
	local score = acDiancitankeVoApi:getScore()
	self.numLb:setString(score)
	local itemY
	if score>=self.rangeTb[4] then
		itemY=self.reward[4]
	elseif score>=self.rangeTb[3] then
		itemY=self.reward[3]
	elseif score>=self.rangeTb[2] then
		itemY=self.reward[2]
	elseif score>=self.rangeTb[1] then
		itemY=self.reward[1]
	end

	local item = G_clone(itemY)
	if self.isMulc then
		item.num=item.num*acDiancitankeVoApi:getMul()
	end
	local reward={item}
	local str = getlocal("activity_diancitanke_getReward",{self:getChaScore(self.tag),item.name,item.num})
	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28,nil,nil,self.bottomStr)
	G_addPlayerAward(item.type,item.key,item.id,item.num,nil,true)
	if  self.isMulc and score>=self.rangeTb[4] then
		local message={key="activity_diancitanke_reward",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_diancitanke_title1"),item.name,item.num}}
          chatVoApi:sendSystemMessage(message)
	end
		
    -- G_showRewardTip(reward,true)
end

function acDiancitankeTab1:getChaScore(tag)
	local score = acDiancitankeVoApi:getScore()
	local shuaijianScore = math.ceil(self.lastScore*acDiancitankeVoApi:getDecay(tag))
	return score-shuaijianScore
end



function acDiancitankeTab1:scoreToRadial(score)
	return score*(180/self.MaxRange)
end

function acDiancitankeTab1:setRotation(score)
	if score>360 then
		score=360
	elseif score<0 then
		score=0
	end
	self.zhizhenSp2:setRotation(math.ceil(self:scoreToRadial(score)*0.5-90))

	local rotation = self:getRotation(self:scoreToRadial(score))
	self.zhizhenSp:setRotation(self:getRotation(score)-90)
end

function acDiancitankeTab1:getRotation(score)
	local rotation = self:scoreToRadial(score)
	if rotation>180 then
		rotation=180
	elseif rotation<0 then
		rotation=0
	end
	return rotation
end

function acDiancitankeTab1:getRunAction(tag)
	local shuaijianScore = math.ceil(self.lastScore*acDiancitankeVoApi:getDecay(tag))
	local rotation0 = self:getRotation(self.lastScore)
	local rotation1 = self:getRotation(shuaijianScore)
	local s1 = math.abs((rotation1-rotation0)/60)
	local rotation2 = self:getRotation(acDiancitankeVoApi:getScore())
	local s2 = math.abs((rotation2-rotation1)/60)
	local rotation3 = rotation2+2
	local s3 = 5/60
	local rotation4 = rotation2-2
	local s4 = 10/60

	
	if rotation3>180 then
		rotation3=180
	end
	if rotation4<0 then
		rotation4=0
	end
	local acArr=CCArray:create()
	local actRo1 = CCRotateTo:create(s1,rotation1-90)
	local actRo2 = CCRotateTo:create(s2,rotation2-90)
	local actRo3 = CCRotateTo:create(s3,rotation3-90)
	local actRo4 = CCRotateTo:create(s4,rotation4-90)
	local actRo5 = CCRotateTo:create(s3,rotation2-90)

	local function setChuaijian()
		self.numLb:setString(shuaijianScore)
	end
	local callFunc1=CCCallFunc:create(setChuaijian)

	local function stopac()
		self:stopPlayAnimation()
	end
	local callFunc2=CCCallFunc:create(stopac)
	local delay=CCDelayTime:create(0.5)

	 acArr:addObject(actRo1) -- 衰减
	 acArr:addObject(callFunc1)  -- 设置衰减值
	 acArr:addObject(delay)  -- 停顿
	 acArr:addObject(actRo2)  -- 回复到正确
	 acArr:addObject(actRo3)  -- 正确+5
	 acArr:addObject(actRo4)  -- 正确-5
	 acArr:addObject(actRo5)  -- 正确
	 acArr:addObject(callFunc2)  -- 设置停止状态

	local seq=CCSequence:create(acArr)
	self.zhizhenSp:runAction(seq)

	self:getRunAction2(tag)
end

function acDiancitankeTab1:getRunAction2(tag)
	local shuaijianScore = math.ceil(self.lastScore*acDiancitankeVoApi:getDecay(tag))
	local rotation0 = self.lastScore
	local rotation1 = shuaijianScore
	local s1 = math.abs((rotation1-rotation0)/60)
	local rotation2 = math.ceil(self:scoreToRadial(acDiancitankeVoApi:getScore())*0.5)
	local s2 = math.abs((rotation2*2-rotation1)/60)
	local rotation3 = rotation2+2
	local s3 = 5/60
	local rotation4 = rotation2-2
	local s4 = 10/60

	
	if rotation3>180 then
		rotation3=180
	end
	if rotation4<0 then
		rotation4=0
	end
	local acArr=CCArray:create()
	-- local actRo1 = CCRotateTo:create(s1,rotation1-90)
	local actRo2 = CCRotateTo:create(s2,rotation2-90)
	local actRo3 = CCRotateTo:create(s3,rotation3-90)
	local actRo4 = CCRotateTo:create(s4,rotation4-90)
	local actRo5 = CCRotateTo:create(s3,rotation2-90)


	local delay=CCDelayTime:create(0.5 + s1)
	 acArr:addObject(delay)  -- 停顿
	 acArr:addObject(actRo2)  -- 回复到正确
	 acArr:addObject(actRo3)  -- 正确+5
	 acArr:addObject(actRo4)  -- 正确-5
	 acArr:addObject(actRo5)  -- 正确

	local seq=CCSequence:create(acArr)
	self.zhizhenSp2:runAction(seq)

end

function acDiancitankeTab1:clearMengSp()
	self.timerSprite1:setPercentage(0)
	self.timerSprite2:setPercentage(0)
	self.timerSprite3:setPercentage(0)
end

function acDiancitankeTab1:setMengSp(tag)
	local mengTb
	local bianhuaScore = self:getChaScore(tag)
	-- local score = acDiancitankeVoApi:getScore()
	local num=0
	if tag==1 then
		mengTb=self.oneMeng
		num=bianhuaScore/self.addValSmall*100
		self.timerSprite1:setPercentage(num)
	elseif tag==2 then
		mengTb=self.twoMeng
		num=bianhuaScore/self.addValMid*100
		self.timerSprite2:setPercentage(num)
	elseif tag==3 then
		mengTb=self.threeMeng
		num=bianhuaScore/self.addValBig*100
		self.timerSprite3:setPercentage(num)
	end
	
end

function acDiancitankeTab1:initShenHe()
	self.bottomStr=""
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acDiancitankeVoApi.name)
        local reward = FormatItem(rewardData)[1]

        self.kh=37
        self.kh2=55
        self.isShenHe=true
        self.addStr=getlocal("sh_active_diancitanke_chongneng")
        -- self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        -- self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_diancitanke_shenHeDesc",{reward.name})
        -- local cost=acJunshijiangtanVoApi:getOneCost(self.flag)
        self.tabStr = {"\n",getlocal("sh_activity_diancitanke_tab1_tip4"),"\n",getlocal("sh_activity_diancitanke_tab1_tip3",{reward.name}),"\n",getlocal("sh_activity_diancitanke_tab1_tip2",{acDiancitankeVoApi:getDecay(1)*100 .. "%%"}),"\n",getlocal("sh_activity_diancitanke_tab1_tip1",{reward.name}),"\n"}
        -- self.descStr=getlocal("sh_activity_junshijiangtan_desc",{reward.name})
    else
    	self.kh=0
    	self.kh2=0
    	self.isShenHe=false
        -- self.btnLab1=""
        -- self.btnLab2=""
        self.shenheLb=""
        self.addStr=""
        self.tabStr = {"\n",getlocal("activity_diancitanke_tab1_tip3"),"\n",getlocal("activity_diancitanke_tab1_tip2",{acDiancitankeVoApi:getDecay(1)*100 .. "%%"}),"\n",getlocal("activity_diancitanke_tab1_tip1"),"\n"}
        -- self.descStr=getlocal("activity_junshijiangtan_desc")
    end
end
function acDiancitankeTab1:updataShenHe(isFree)
    if base.harmonyversion==1 then
        self.timerSprite1:setVisible(false)
        self.timerSprite2:setVisible(false)
        self.timerSprite3:setVisible(false)
        self.timerSpp1:setVisible(false)
        self.timerSpp2:setVisible(false)
        self.timerSpp3:setVisible(false)
    else
        self.timerSprite1:setVisible(true)
        self.timerSprite2:setVisible(true)
        self.timerSprite3:setVisible(true)
        self.timerSpp1:setVisible(true)
        self.timerSpp2:setVisible(true)
        self.timerSpp3:setVisible(true)
    end
end

function acDiancitankeTab1:dispose()
	self.bgLayer=nil
    self.layerNum=nil
	self.mulSp=nil
	self.isMulc=nil
	self.costLb1=nil
	self.gemIcon=nil
	self.shouFeiItem2=nil
	self.shouFeiItem3=nil
	self.isToday=nil
	self.touchDialogBg=nil
	self.lastScore=nil
	self.state = nil
	self.MaxRange = nil
	self.addValSmall = nil
    self.addValMid = nil
    self.addValBig = nil
    self.rangeTb = nil
    self.tag = nil

end

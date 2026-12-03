acDocksupervisorTab1={}

function acDocksupervisorTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
	self.fastTickIndex=nil
	return nc
end

function acDocksupervisorTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	
	self:initShenHe()
	self:initTitle()
	self:initMid()
	self:initEnd()
	self:refresh()
	return self.bgLayer
end

function acDocksupervisorTab1:initTitle()
  local addH=5
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acDocksupervisorVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local aid,tankId=acDocksupervisorVoApi:getTankId()
    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_docksupervisor_Tab1_desc",{getlocal(tankCfg[tankId].name)}),25,kCCTextAlignmentLeft)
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

function acDocksupervisorTab1:initMid()
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bkg = CCSprite:create("public/acdsvr_boat_bkg.jpg")
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	bkg:setAnchorPoint(ccp(0.5,1))
	bkg:setScaleY( (G_VisibleSizeHeight-190)/bkg:getContentSize().height )
	bkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-160))
	self.bgLayer:addChild(bkg)

	local tankIdStr = acDocksupervisorVoApi:getTankId()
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

	local sy=G_VisibleSizeHeight-400
	if G_isIphone5()==false and G_isIphoneX() == false then
		sy=G_VisibleSizeHeight-280
	end

	local shipBkg = LuaCCSprite:createWithSpriteFrameName("acdsvr_boat_bkg2.png",function()end)
    shipBkg:setAnchorPoint(ccp(0.5,0.5))
    shipBkg:setPosition(G_VisibleSizeWidth*0.5+120, sy-200)
    self.bgLayer:addChild(shipBkg)

	local iconUrl = tankCfg[tankId].iconBig
	local shipSp = LuaCCSprite:createWithSpriteFrameName(iconUrl,touchaTank)
	shipSp:setTouchPriority(-(self.layerNum-1)*20-3)
	shipSp:setAnchorPoint(ccp(0.5,0.5))
	shipSp:setScale(0.8)
	shipSp:setPosition(ccp(G_VisibleSizeWidth*0.5+120, sy-200))
	self.bgLayer:addChild(shipSp)

	local shipBtn = LuaCCSprite:createWithSpriteFrameName("acdsvr_boat_btn1.png",touchaTank)
    shipBtn:setAnchorPoint(ccp(1,0.5))
    shipBtn:setTouchPriority(-(self.layerNum-1)*20-3);
    shipBtn:setPosition(G_VisibleSizeWidth-30, sy-300)
    self.bgLayer:addChild(shipBtn)

	self.lbTb={}
	local touchNum=4
	local vo=acDocksupervisorVoApi:getAcVo()
	for i=1,4 do
		local nodeSp = LuaCCSprite:createWithSpriteFrameName("acdsvr_icon_plus1.png",function()end)
		nodeSp:setOpacity(0)
		self.bgLayer:addChild(nodeSp,2)
		nodeSp:setPosition(45,sy-i*80)
		nodeSp:setTouchPriority(-(self.layerNum-1)*20-touchNum+1);
		nodeSp:setAnchorPoint(ccp(0.5,0.5))

		local function showListHandler(hd,fn,idx)
		   	local function realBuyFragment(useNum)
		   		local function lotteryCallback(fn,data)
			        local ret,sData=base:checkServerData(data)
			        if ret==true then
			        	playerVoApi:setValue("gems",playerVoApi:getGems()-vo.costTb[idx]*useNum)

			        	acDocksupervisorVoApi:updateData(sData.data.docksupervisor)
						self:refresh()
						local getTb={}
	                    for k,v in pairs(sData.data.buyinfo) do
	                    	table.insert(getTb,FormatItem(v)[1])
						end
	                    G_showRewardTip(getTb,true)
			        end
				end
		    	socketHelper:docksupervisor_buyfragment("t_t"..idx,useNum,lotteryCallback)
		   	end
		    -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realBuyFragment,getlocal("dialog_title_prompt"),getlocal("activity_stormrocket_buyFragment",{vo.costTb[idx],buyNum}),nil,self.layerNum+1)

			local buyNum=vo.needTb[idx]
			local buyObj={dsv={}}
			buyObj.dsv["t_t"..idx]=1
	        smallDialog:showbuyThingsDialog("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,"ac_docksupervisor_tab1_buy_tip",realBuyFragment,99,buyObj,"ac_docksupervisor_tab1_xiaohao",vo.costTb[idx],buyNum)
	    end
	    local sp1 = LuaCCSprite:createWithSpriteFrameName("acdsvr_icon"..i..i..".png",showListHandler)
	    sp1:setAnchorPoint(ccp(0,0.5))
	    sp1:setTouchPriority(-(self.layerNum-1)*20-touchNum);
	    sp1:setPosition(0,nodeSp:getContentSize().height*0.5)
	    nodeSp:addChild(sp1)
	    sp1:setTag(i)

	    local sp2 = LuaCCSprite:createWithSpriteFrameName("acdsvr_icon_bkg.png",showListHandler)
	    sp2:setAnchorPoint(ccp(0,0.5))
	    sp2:setTouchPriority(-(self.layerNum-1)*20-touchNum);
	    sp2:setPosition(sp1:getPositionX()+sp1:getContentSize().width+5,nodeSp:getContentSize().height*0.5)
	    nodeSp:addChild(sp2)
	    sp2:setTag(i)

	    local lb=GetTTFLabel(getlocal("ac_docksupervisor_lb"..i),18)
		lb:setAnchorPoint(ccp(0.5,0))
	    lb:setPosition(ccp(sp2:getContentSize().width*0.5,sp2:getContentSize().height*0.5))
	    sp2:addChild(lb,1)

	    local lb2=GetTTFLabel(getlocal("0/0"),18)
		lb2:setAnchorPoint(ccp(0.5,1))
	    lb2:setPosition(ccp(sp2:getContentSize().width*0.5,sp2:getContentSize().height*0.5))
	    sp2:addChild(lb2,1)
	    table.insert(self.lbTb,lb2)

	    local sp3 = LuaCCSprite:createWithSpriteFrameName("acdsvr_icon_plus1.png",showListHandler)
	    sp3:setAnchorPoint(ccp(0,0.5))
	    sp3:setTouchPriority(-(self.layerNum-1)*20-touchNum);
	    sp3:setPosition(sp2:getPositionX()+sp2:getContentSize().width+5,nodeSp:getContentSize().height*0.5)
	    nodeSp:addChild(sp3)
	    sp3:setTag(i)
	end
end

function acDocksupervisorTab1:initEnd()
	local sy=20
	-- if G_isIphone5()==true then
		-- sy=20
	-- end

	local vo=acDocksupervisorVoApi:getAcVo() 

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
    heroMenu:setPosition(ccp(30,200+sy))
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

		    local vo=acDocksupervisorVoApi:getAcVo()
			local free=0							--是否是第一次免费
			if acDocksupervisorVoApi:isToday()==true then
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
		        	
		        	local vo=acDocksupervisorVoApi:getAcVo()
		        	if tag==1 then
		        		if acDocksupervisorVoApi:isFree()==false then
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
		        		if acDocksupervisorVoApi:isFree() then      
		                    local vo=acDocksupervisorVoApi:getAcVo()
		                    if vo and vo.t then
		                        vo.t=G_getWeeTs(base.serverTime)
		                    end
		                end

	                    local getTb={}
                        local bottomStr=""
	                    if base.harmonyversion==1 and sData.data.docksupervisor and sData.data.docksupervisor.hReward then
	                        local rd=FormatItem(sData.data.docksupervisor.hReward[1])[1]
	                        table.insert(getTb,{award=rd})
	                    end

	                    for k,v in pairs(sData.data.reward) do
	                    	table.insert(getTb,{award=FormatItem(v)[1]})
						end

						for m,n in pairs(getTb) do
							local awd=n.award
							G_addPlayerAward(awd.type,awd.key,awd.id,awd.num)
						end

	                    -- G_showRewardTip(getTb,true,nil,nil,false)
	                    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    					acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),getTb,nil,true,self.layerNum+1,nil,true,true,nil,true)

	                    acDocksupervisorVoApi:updateData(sData.data.docksupervisor)
						self:refresh()
					end
					
					
		        end
			end
			local isFree=0
			if acDocksupervisorVoApi:isFree() then
				isFree=1
			end
		    socketHelper:docksupervisor_drawreward(num,isFree,lotteryCallback)
		-- end
		
	end

	local leftPosX=rewardBg:getContentSize().width/2-150
	local rightPosX=rewardBg:getContentSize().width/2+150

	local lbY=80+sy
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

	local btnY=30+sy
	local lotteryOneBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnCallback,1,self.btnLab1,BtnStrSize)
	lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu=CCMenu:createWithItem(lotteryOneBtn)
    lotteryMenu:setPosition(ccp(leftPosX,btnY))
    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu,2)

	local lotteryTenBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnCallback,2,self.btnLab2,BtnStrSize)
	lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
    local lotteryMenu1=CCMenu:createWithItem(lotteryTenBtn)
    lotteryMenu1:setPosition(ccp(rightPosX,btnY))
    lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(lotteryMenu1,2)
    self.lotteryTenBtn = lotteryTenBtn

    if acDocksupervisorVoApi:isFree() then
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
    self.shenHedescLb:setPosition(ccp(rewardBg:getContentSize().width/2,100+sy))
    self.shenHedescLb:setColor(G_ColorYellowPro)
    rewardBg:addChild(self.shenHedescLb)

    local function heHandler()
    	local function lotteryCallback(fn,data)
	        local ret,sData=base:checkServerData(data)
	        if ret==true then
	        	acDocksupervisorVoApi:updateData(sData.data.docksupervisor)
				self:refresh()
				local getTb={}
	        	for k,v in pairs(sData.data.docksupervisor.reward) do
                	table.insert(getTb,FormatItem(v)[1])
				end
				for m,n in pairs(getTb) do
					G_addPlayerAward(n.type,n.key,n.id,n.num)
				end
                G_showRewardTip(getTb,true)
	        end
		end
	    socketHelper:docksupervisor_composeship(lotteryCallback)
    end
    local heBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",heHandler,1,getlocal("ac_docksupervisor_tab1_hecheng",{0}),25,11)
	heBtn:setAnchorPoint(ccp(0.5,0))
    local heMenu=CCMenu:createWithItem(heBtn)
    heMenu:setPosition(ccp(rewardBg:getContentSize().width*0.5,150+sy))
    heMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardBg:addChild(heMenu,2)
    self.heBtn=heBtn
end

function acDocksupervisorTab1:refresh()
	local vo=acDocksupervisorVoApi:getAcVo()
	local sy=20
	-- if G_isIphone5()==true then
		-- sy=20
	-- end
	local leftPosX=(G_VisibleSizeWidth-60)*0.5-150
	local lbY=80+sy

	local oneGems=vo.cost1
	if acDocksupervisorVoApi:isFree() then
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
	tolua.cast(self.heBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ac_docksupervisor_tab1_hecheng",{self:getHeMaxNum()}))
	self.heBtn:setEnabled(false)
	local isAll=0
	for i=1,4 do
		self.lbTb[i]:setString(0)
		for k,v in pairs(vo.r or {}) do
			if ("t_t"..i)==k then
				local lb=self.lbTb[i]
				local needNum=vo.needTb[i]
				-- self.lbTb[i]:setString(getlocal("ac_docksupervisor_tab1_lb"..i,{v}))
				lb:setString(v.."/"..needNum)
				if v<needNum then
					lb:setColor(G_ColorRed)
					self.heBtn:setEnabled(false)
				else
					isAll=isAll+1
					lb:setColor(ccc3(12,255,0))
				end
			end
		end
	end
	if isAll>=4 then
		self.heBtn:setEnabled(true)
	end
end

function acDocksupervisorTab1:showAward(item,isUnlock, bottomStr)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showRewardItemDialog("TankInforPanel.png",CCSizeMake(550,450),CCRect(130, 50, 1, 1),getlocal("BossBattle_lookReward"),award,false,self.layerNum+1,callFun)
end

function acDocksupervisorTab1:disposeRewardLayer()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")
    self:clearChildLayer()
    
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)                   
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

function acDocksupervisorTab1:getHeMaxNum()
	local vo=acDocksupervisorVoApi:getAcVo()
	local maxNum=99999
	if vo.r and SizeOfTable(vo.r)==4 then
		for k,v in pairs(vo.r) do
			maxNum=math.min(maxNum,v)
		end
	else
		maxNum=0
	end
	return maxNum
end

function acDocksupervisorTab1:initShenHe()
	local version = acDocksupervisorVoApi:getAcVo().version
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acDocksupervisorVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_docksupervisor_shenHeDesc",{reward.name})
        self.descStr=getlocal("sh_activity_Docksupervisor_desc4")
        self.tabStr = {"\n",getlocal("sh_ac_docksupervisor_info5"),"\n",getlocal("sh_ac_docksupervisor_info4"),"\n",getlocal("sh_ac_docksupervisor_info3"),"\n",getlocal("sh_ac_docksupervisor_info2",{reward.name}),"\n",getlocal("sh_ac_docksupervisor_info1",{reward.name}),"\n"}
        
    else
        self.btnLab1=getlocal("active_lottery_btn1")
        self.btnLab2=getlocal("active_lottery_btn2")
        self.shenheLb=""
        self.descStr=getlocal("activity_Docksupervisor_desc4")
        self.tabStr = {"\n",getlocal("ac_docksupervisor_info4"),"\n",getlocal("ac_docksupervisor_info3"),"\n",getlocal("ac_docksupervisor_info2"),"\n",getlocal("ac_docksupervisor_info1"),"\n"}
        
    end
end

function acDocksupervisorTab1:clearChildLayer()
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

function acDocksupervisorTab1:recordHandler()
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
    socketHelper:docksupervisor_getReportLog(callback)
end


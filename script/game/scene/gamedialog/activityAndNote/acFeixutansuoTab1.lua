acFeixutansuoTab1={}

function acFeixutansuoTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
	self.heightTab={}
	self.rewardList={}

	self.citySp = {}
	return nc
end

function acFeixutansuoTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.isToday=acFeixutansuoVoApi:isToday()
  self:initShenHe()
	self:initLayer1()
	return self.bgLayer
end
function acFeixutansuoTab1:initLayer1( ... )
	local function bgClick()
  	end
  
  local w = G_VisibleSizeWidth - 50 -- 背景框的宽度
  local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newPanelBg.png",CCRect(20, 20, 10, 10),bgClick)
  backSprie:setContentSize(CCSizeMake(w, 200))
  backSprie:setAnchorPoint(ccp(0.5,0))
  backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 365))
  self.bgLayer:addChild(backSprie)
  
  local function touch(tag,object)
    PlayEffect(audioCfg.mouseClick)
    local tabColor ={};
    local td=smallDialog:new()
    
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,{nil,G_ColorRed,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil},nil,nil,true)
    sceneGame:addChild(dialog,self.layerNum+1)
  end

  w = w - 10 -- 按钮的x坐标
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
  menuItemDesc:setAnchorPoint(ccp(1,1))
  menuItemDesc:setScale(0.8)
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  menuDesc:setPosition(ccp(70, 190))
  backSprie:addChild(menuDesc)
  
  w = w - menuItemDesc:getContentSize().width

  local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),25)
  acLabel:setAnchorPoint(ccp(0.5,1))
  acLabel:setPosition(ccp((G_VisibleSizeWidth - 20)/2+50, 190))
  backSprie:addChild(acLabel)
  acLabel:setColor(G_ColorYellow)

  local acVo = acFeixutansuoVoApi:getAcVo()
  local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
  local messageLabel=GetTTFLabel(timeStr,22)
  messageLabel:setAnchorPoint(ccp(0.5,1))
  messageLabel:setPosition(ccp((G_VisibleSizeWidth - 20)/2+50, 150))
  messageLabel:setColor(G_ColorYellowPro)
  backSprie:addChild(messageLabel)

  local aid,tankID = acFeixutansuoVoApi:getTankID()
  local function showTankInfo( ... )
  	require "luascript/script/componet/tankInfoDialog"
    local function battleCallback( ... )
      self:startbattle()
    end
    tankInfoDialog:create(nil,tankID,self.layerNum+1, nil)
  end


  local version = acFeixutansuoVoApi:getVersion()
  local iconLeft
  local iconPaoGuan = nil
  local iconPosW=110

  iconLeft = tankCfg[tankID].iconBig
  local icon = LuaCCSprite:createWithSpriteFrameName(iconLeft,showTankInfo)
  icon:setTouchPriority(-(self.layerNum-1)*20-5)
  icon:setAnchorPoint(ccp(0.5,0.5))
  icon:setScale(0.5)
  icon:setPosition(iconPosW,90)
  backSprie:addChild(icon)

  local upLb = nil 
  	if version ==1 or version ==nil then
  		upLb = getlocal("activity_feixutansuo_content",{getlocal(tankCfg[tankID].name)})
  	elseif version ==2 then
  		upLb = getlocal("activity_feixutansuo_content2",{getlocal(tankCfg[tankID].name)})
  	elseif version ==3 then
  		upLb = getlocal("activity_feixutansuo_content3",{getlocal(tankCfg[tankID].name)})
  	elseif version ==4 then
  		upLb = getlocal("activity_feixutansuo_content4",{getlocal(tankCfg[tankID].name)})
  	elseif version ==5 then
  		upLb = getlocal("activity_feixutansuo_content5",{getlocal(tankCfg[tankID].name)})
  	elseif version ==6 then
  		upLb = getlocal("activity_feixutansuo_content6",{getlocal(tankCfg[tankID].name)})
  	elseif version ==7 then
  		upLb = getlocal("activity_feixutansuo_content7",{getlocal(tankCfg[tankID].name)})
  	elseif version ==8 then
  		upLb = getlocal("activity_feixutansuo_content8",{getlocal(tankCfg[tankID].name)})
  	end

  local desTv, desLabel = G_LabelTableView(CCSizeMake(w-120, 110),upLb,22,kCCTextAlignmentLeft)
  backSprie:addChild(desTv)
  desTv:setPosition(ccp(190,10))
  desTv:setAnchorPoint(ccp(0,0))
  desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  desTv:setMaxDisToBottomOrTop(100)


    self.background=LuaCCScale9Sprite:createWithSpriteFrameName("newPanelBg.png",CCRect(20,20,10,10),function () end)
	self.background:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,155))
	self.background:setAnchorPoint(ccp(0.5,1))
	self.background:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 370))
	self.bgLayer:addChild(self.background)

	local titleLb = GetTTFLabelWrap(getlocal("activity_feixutansuo_rewardTitle"),25,CCSizeMake(self.background:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	titleLb:setAnchorPoint(ccp(0.5,1))
	titleLb:setPosition(self.background:getContentSize().width/2,self.background:getContentSize().height-10)
	self.background:addChild(titleLb)

	self.noTansuoLb = GetTTFLabelWrap(getlocal("activity_feixutansuo_noReward"),25,CCSizeMake(self.background:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	self.noTansuoLb:setAnchorPoint(ccp(0.5,0.5))
	self.noTansuoLb:setPosition(self.background:getContentSize().width/2,self.background:getContentSize().height/2)
	self.background:addChild(self.noTansuoLb)

	self:updateShowTv()

    local mapScaleH
	  if G_isIphone5() == true or G_isIphoneX() == true then
        mapScaleH=360
	  else
        mapScaleH=210
	  end
CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
local mapSp=CCSprite:create("public/allianceWar2/allianceWar2_select_map.jpg")
CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	mapSp:setScaleX((self.bgLayer:getContentSize().width-50)/mapSp:getContentSize().width)
	mapSp:setScaleY(mapScaleH/mapSp:getContentSize().height)
	mapSp:setAnchorPoint(ccp(0.5,1))
	mapSp:setPosition(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight - 530)
	self.bgLayer:addChild(mapSp)

local function cTouch()
end
local bordBg=LuaCCScale9Sprite:createWithSpriteFrameName("RegionalWarDialogBg.png",CCRect(20,20,10,10),cTouch)
bordBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,mapScaleH))
bordBg:setAnchorPoint(ccp(0.5,1))
bordBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-530))
self.bgLayer:addChild(bordBg,5)

	for i=1,4 do
		local cityIconStr=""
		local posX --= 120+(i-1)*250
		local posY --= mapSp:getContentSize().height/2-((i-1)%2）*(mapSp:getContentSize().height-140)-20

		local arrowPos
		local aimPos
		local arrow=CCSprite:createWithSpriteFrameName("GuideArow.png")
        arrow:setAnchorPoint(ccp(0.5,0.5))
        mapSp:addChild(arrow)

        local redArrow
		if i == 1 then
			cityIconStr="serverWar_building_blue.png"
			arrow:setRotation(180)
			posX=70
			posY=mapSp:getContentSize().height-80
			arrowPos=ccp(posX,mapSp:getContentSize().height/4+50)
			aimPos=ccp(posX,mapSp:getContentSize().height/4+20)
			arrow:setPosition(arrowPos)

			redArrow=CCSprite:createWithSpriteFrameName("CheckPointArow.png")
			redArrow:setRotation(80)
	        redArrow:setAnchorPoint(ccp(0.5,0.5))
	        redArrow:setPosition(130,160)
            redArrow:setScale(0.6)
	        mapSp:addChild(redArrow)
		elseif i==2 then
			cityIconStr="serverWar_building_red.png"
			posX=200
			posY=100
			arrow:setRotation(0)
			arrowPos=ccp(posX,mapSp:getContentSize().height/4*3-30)
			aimPos=ccp(posX,mapSp:getContentSize().height/4*3)
			arrow:setPosition(arrowPos)
			redArrow=CCSprite:createWithSpriteFrameName("CheckPointArow.png")
	        redArrow:setAnchorPoint(ccp(0.5,0.5))
	        redArrow:setPosition(260,140)
	        --redArrow:setRotation(40)
            redArrow:setScale(0.6)
	        mapSp:addChild(redArrow)
		elseif i==3 then
			cityIconStr="serverWar_building_center.png"
			posX=360
			posY=mapSp:getContentSize().height-100
			arrow:setRotation(180)
			arrowPos=ccp(posX,mapSp:getContentSize().height/4+20)
			aimPos=ccp(posX,mapSp:getContentSize().height/4-10)
			arrow:setPosition(arrowPos)
			redArrow=CCSprite:createWithSpriteFrameName("CheckPointArow.png")
	        redArrow:setAnchorPoint(ccp(0.5,0.5))
	        redArrow:setPosition(400,140)
	        redArrow:setRotation(90)
            redArrow:setScale(0.6)
	        mapSp:addChild(redArrow)

		elseif i== 4 then
			cityIconStr="serverWar_building_base.png"
			posX=480
			posY=100
			arrow:setRotation(0)
			arrowPos=ccp(posX,mapSp:getContentSize().height/4*3+10)
			aimPos=ccp(posX,mapSp:getContentSize().height/4*3-20)
			arrow:setPosition(arrowPos)
		end

		local function showArrowAction()
            local mvTo=CCMoveTo:create(0.35,aimPos)
            local mvBack=CCMoveTo:create(0.35,arrowPos)
            local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
            arrow:runAction(CCRepeatForever:create(seq))
        end
        local fadeIn=CCFadeIn:create(0.3)
        --arrow:setOpacity(0)
        local ffunc=CCCallFuncN:create(showArrowAction)
        local fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
        arrow:runAction(fseq)

		

        local lockPointSp=GraySprite:createWithSpriteFrameName(cityIconStr)
        lockPointSp:setScaleX(mapSp:getContentSize().width/(self.bgLayer:getContentSize().width-30)*0.8)
        lockPointSp:setScaleY(mapSp:getContentSize().height/mapScaleH*0.8)
        lockPointSp:setAnchorPoint(ccp(0.5,0.5))
        lockPointSp:setPosition(ccp(posX,posY))
        mapSp:addChild(lockPointSp,5)
        --lockPointSp:setScale(0.8)

        local function clickHandler( ... )
        	local rewardCfg = acFeixutansuoVoApi:getRewardByID(i)
        	-- local content = FormatItem(rewardCfg)
        	local td = acFeixutansuoRewardTip:new()
        	td:init("PanelHeaderPopup.png",getlocal("activity_feixutansuo_tipTitle",{i}),getlocal("activity_feixutansuo_rewardDesc"),rewardCfg,nil,self.layerNum+1)
        end

        local checkPointSp=LuaCCSprite:createWithSpriteFrameName(cityIconStr,clickHandler)
        checkPointSp:setPosition(ccp(posX,posY))
        checkPointSp:setAnchorPoint(ccp(0.5,0.5))
        checkPointSp:setTouchPriority(-(self.layerNum-1)*20-5)
        checkPointSp:setIsSallow(true)
        checkPointSp:setScaleX(mapSp:getContentSize().width/(self.bgLayer:getContentSize().width-30)*0.8)
        checkPointSp:setScaleY(mapSp:getContentSize().height/mapScaleH*0.8)
        mapSp:addChild(checkPointSp,4)
        --checkPointSp:setScale(0.8)

        self.citySp[i]={}
        self.citySp[i].checkPointSp = checkPointSp
        self.citySp[i].lockPointSp = lockPointSp
        self.citySp[i].arrow = arrow
	end

	self:updateShowMap()

	local gemCost=acFeixutansuoVoApi:getLotteryOnceCost()--cfg.serverreward.gemCost
	local oneGems=gemCost       --一次抽奖需要金币
	local tenGems=acFeixutansuoVoApi:getLotteryTenCost()      --十次抽奖需要金币
	local vipCost = acFeixutansuoVoApi:getVipCost()
	local vipTotal = acFeixutansuoVoApi:getVipTansuoTotal()
	local vipHadNum = acFeixutansuoVoApi:getVipHadTansuoNum()

      local leftPosX=self.bgLayer:getContentSize().width/2-200
      local centerPosX = self.bgLayer:getContentSize().width/2
      local rightPosX=self.bgLayer:getContentSize().width/2+200

      local lbY=200
      local iconY = 150
      local btnY = 70
      self.goldSp1=CCSprite:createWithSpriteFrameName("IconGold.png")
      self.goldSp1:setAnchorPoint(ccp(0,0.5))
      self.goldSp1:setPosition(ccp(leftPosX,iconY-20))
      self.bgLayer:addChild(self.goldSp1)
      self.goldSp1:setScale(1.5)

      self.gemsLabel1=GetTTFLabel(oneGems,25)
      self.gemsLabel1:setAnchorPoint(ccp(1,0.5))
      self.gemsLabel1:setPosition(ccp(leftPosX,iconY-20))
      self.bgLayer:addChild(self.gemsLabel1,1)

      --[[local iconSP1 = CCSprite:createWithSpriteFrameName("Telescope.png")
      iconSP1:setAnchorPoint(ccp(0.5,0.5))
      iconSP1:setPosition(leftPosX,iconY)
      self.bgLayer:addChild(iconSP1)--]]

      local goldSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
      goldSp2:setAnchorPoint(ccp(0,0.5))
      goldSp2:setPosition(ccp(centerPosX,iconY-20))
      self.bgLayer:addChild(goldSp2)
      goldSp2:setScale(1.5)

      self.gemsLabel2=GetTTFLabel(tenGems,25)
      self.gemsLabel2:setAnchorPoint(ccp(1,0.5))
      self.gemsLabel2:setPosition(ccp(centerPosX,iconY-20))
      self.bgLayer:addChild(self.gemsLabel2,1)

      --[[ local iconSP2= CCSprite:createWithSpriteFrameName("Telescope.png")
      iconSP2:setAnchorPoint(ccp(0.5,0.5))
      iconSP2:setPosition(centerPosX,iconY)
      self.bgLayer:addChild(iconSP2)--]]


      self.goldSp3=CCSprite:createWithSpriteFrameName("IconGold.png")
      self.goldSp3:setAnchorPoint(ccp(0,0.5))
      self.goldSp3:setPosition(ccp(rightPosX,iconY-20))
      self.bgLayer:addChild(self.goldSp3)
      self.goldSp3:setScale(1.5)

      self.gemsLabel3=GetTTFLabel(vipCost,25)
      self.gemsLabel3:setAnchorPoint(ccp(1,0.5))
      self.gemsLabel3:setPosition(ccp(rightPosX,iconY-20))
      self.bgLayer:addChild(self.gemsLabel3,1)

      local vipLbWidth = rightPosX
      if G_getCurChoseLanguage() =="fr" then
      		vipLbWidth = vipLbWidth-20
      end
      local vipIcon = GetTTFLabel(getlocal("player_photo_titleByVip"),25)
      vipIcon:setAnchorPoint(ccp(0.5,0.5))
      vipIcon:setPosition(vipLbWidth,lbY)
      self.bgLayer:addChild(vipIcon)
      vipIcon:setColor(G_ColorYellow)

      self.vipNum = GetTTFLabel("("..getlocal("scheduleChapter",{vipHadNum,vipTotal})..")",25)
      self.vipNum:setAnchorPoint(ccp(0.5,0.5))
      self.vipNum:setPosition(rightPosX,lbY-35)
      self.bgLayer:addChild(self.vipNum)
      self:updateVipNUm()
	  self:updateShowBtn()
end

function acFeixutansuoTab1:updateShowBtn()
	local free = 0
	if acFeixutansuoVoApi:isToday() == true then
		free = 1
	end
	local gemCost=acFeixutansuoVoApi:getLotteryOnceCost()--cfg.serverreward.gemCost
	local oneGems=gemCost       --一次抽奖需要金币
	local tenGems=acFeixutansuoVoApi:getLotteryTenCost()      --十次抽奖需要金币
	local vipCost = acFeixutansuoVoApi:getVipCost()
	local vipTotal = acFeixutansuoVoApi:getVipTansuoTotal()
	local vipHadNum = acFeixutansuoVoApi:getVipHadTansuoNum()

	  local leftPosX=self.bgLayer:getContentSize().width/2-200
	  local centerPosX = self.bgLayer:getContentSize().width/2
	  local rightPosX=self.bgLayer:getContentSize().width/2+200

	  local lbY=200
      local iconY = 150
      local btnY = 70

	 local function btnCallback(tag,object)
	            if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end 

	          PlayEffect(audioCfg.mouseClick)
	          local free = 0
				if acFeixutansuoVoApi:isToday() == true then
					free = 1
				end
	          local num
	          if tag==1 then
	            if playerVoApi:getGems()<oneGems and free==1 then
	              GemsNotEnoughDialog(nil,nil,oneGems-playerVoApi:getGems(),self.layerNum+1,oneGems)
	              do return end
	            end
	            if free == 0 then
	            	 num=0
	            else
	            	 num=1
	            end
	           
	          elseif tag==2 then
	            if playerVoApi:getGems()<tenGems then
	              GemsNotEnoughDialog(nil,nil,tenGems-playerVoApi:getGems(),self.layerNum+1,tenGems)
	              do return end
	            end
	            num=10
	        	elseif tag == 3 then
	        		if vipTotal==0 then
	        			local function callBack() --充值
					        vipVoApi:showRechargeDialog(self.layerNum+1)
					    end
					    local tsD=smallDialog:new()
					    tsD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("activity_feixutansuo_NoVip"),nil,self.layerNum+1)
	        			do return end
	        		elseif playerVoApi:getGems()<vipCost then
	         			GemsNotEnoughDialog(nil,nil,vipCost-playerVoApi:getGems(),self.layerNum+1,vipCost)
	              		do return end
	              	end
	              	num=99
	          end
	          
	          local function lotteryCallback(fn,data)
	            local ret,sData=base:checkServerData(data)
	            if ret==true then
	                if sData.data==nil then
	                  do return end
	                end
	                
	                if tag==1 and free == 1 then
	                   playerVoApi:setValue("gems",playerVoApi:getGems()-oneGems)
	                elseif tag==2 then
	                   playerVoApi:setValue("gems",playerVoApi:getGems()-tenGems)
	                elseif tag==3 then
	                   playerVoApi:setValue("gems",playerVoApi:getGems()-vipCost)
	                end

	              --刷新活动数据
	                local tipStr=""
	                local getTank1=false
	                local getTank2=false
	                if sData.data["feixutansuo"] then
	                 local awardData=sData.data["feixutansuo"]["clientReward"]
	                  local nameStr 
	                  local content = {}
	                  local chat = false
	                  local aid,tankID = acFeixutansuoVoApi:getTankID()
	                  if awardData then
	                  	for k,v in pairs(awardData) do
		                    local ptype = v[1]
		                    local pID = v[2]
		                    local num = v[3]
		                    local award = {}
		                    local name,pic,desc,id,index,eType,equipId=getItem(pID,ptype)
		                    award={name=name,num=num,pic=pic,desc=desc,id=id,type=ptype,index=index,key=pID,eType=eType,equipId=equipId}
		                    G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
		                   	table.insert(content,{award=award})
		                    if ptype=="o" and pID==aid then
		                    	chat = true
		                    end
		                  end
		                  --G_showRewardTip(content)
	                  end
	                  if sData.data["feixutansuo"]["location"] then
	                  	acFeixutansuoVoApi:updateShowCityID(sData.data["feixutansuo"]["location"])
	                  end
	                  if sData.data["feixutansuo"]["list"] then
	                  	acFeixutansuoVoApi:setRewardList(sData.data["feixutansuo"]["list"])
	                  end
	                  
	                  if tag==3 then
	                  	acFeixutansuoVoApi:addVipHadTansuoNum(1)
	                  end

	                  local function confirmHandler(index)
	                  	if free == 0 then
		                  	acFeixutansuoVoApi:updateLastTime()
		                  	self.isToday=acFeixutansuoVoApi:isToday()
		                  	acFeixutansuoVoApi:updateShow()
		                end
	                      self:updateShowMap()
		                  self:updateVipNUm()
		                  self:updateShowBtn()
		                  self:updateShowTv()
                      end

                      local bottomStr=""
                      if base.harmonyversion==1 and sData.data.feixutansuo and sData.data.feixutansuo.hReward then
                          local rd=FormatItem(sData.data.feixutansuo.hReward[1])[1]
                          G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                          bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
                      end
                      smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,true,nil,nil,nil,nil,nil,nil,nil,bottomStr)
	                  
	                  if chat == true then
	                      --聊天公告
			                local nameData={key=tankCfg[tankID].name,param={}}
			                local message={key="activity_feixutansuo_tansuo_chatSystemMessage",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),nameData}}
			                chatVoApi:sendSystemMessage(message)
		            	end
	                end
	              end
	           end
	         if tag == 3 then
	         	local function sureClick( ... )
	         		socketHelper:activityFeixutansuoTansuo(num,lotteryCallback)
	         	end
	         	local tsD=smallDialog:new()
				tsD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureClick,getlocal("dialog_title_prompt"),getlocal("activity_feixutansuo_VipTansuo",{vipCost}),nil,self.layerNum+1)
	         else
	         	socketHelper:activityFeixutansuoTansuo(num,lotteryCallback)
	         end
	      end	 	
	   local function btnCall1()
       btnCallback(1)
     end
     local function btnCall2()
       btnCallback(2)
     end
     local function btnCall3()
       btnCallback(3)
     end
		if self.lotteryTenBtn == nil then
			self.lotteryTenBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",btnCallback,2,getlocal("activity_feixutansuo_continuousBtn"),25)
		    self.lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
		    local lotteryMenu1=CCMenu:createWithItem(self.lotteryTenBtn)
		    lotteryMenu1:setPosition(ccp(centerPosX,btnY))
		    lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-3)
		    self.bgLayer:addChild(lotteryMenu1,2)

        self.shBtn2=G_getShenHe_btn1(2,self.btnLab2,self.btnLab22,0,btnCall2)
        self.shBtn2.btn:setAnchorPoint(ccp(0.5,0.5))
        self.menuDesc2=CCMenu:createWithItem(self.shBtn2.btn)
        self.menuDesc2:setTouchPriority(-(self.layerNum-1)*20-3)
        self.menuDesc2:setPosition(ccp(centerPosX,btnY))
        self.bgLayer:addChild(self.menuDesc2,2)
		end
	    
		if self.vipBtn == nil then
		    self.vipBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",btnCallback,3,getlocal("activity_feixutansuo_highBtn"),25)
		 	self.vipBtn:setAnchorPoint(ccp(0.5,0.5))
			local vipMenu=CCMenu:createWithItem(self.vipBtn)
			vipMenu:setPosition(ccp(rightPosX,btnY))
			vipMenu:setTouchPriority(-(self.layerNum-1)*20-3)
			self.bgLayer:addChild(vipMenu,2)

      self.shBtn3=G_getShenHe_btn1(2,self.btnLab3,self.btnLab33,0,btnCall3)
      self.shBtn3.btn:setAnchorPoint(ccp(0.5,0.5))
      self.menuDesc3=CCMenu:createWithItem(self.shBtn3.btn)
      self.menuDesc3:setTouchPriority(-(self.layerNum-1)*20-3)
      self.menuDesc3:setPosition(ccp(rightPosX,btnY))
      self.bgLayer:addChild(self.menuDesc3,2)
		end

	   if self.shBtn1==nil then
        self.shBtn1=G_getShenHe_btn1(2,self.btnLab1,self.btnLab11,0,btnCall1)
        self.shBtn1.btn:setAnchorPoint(ccp(0.5,0.5))
        self.menuDesc1=CCMenu:createWithItem(self.shBtn1.btn)
        self.menuDesc1:setTouchPriority(-(self.layerNum-1)*20-3)
        self.menuDesc1:setPosition(ccp(leftPosX,btnY))
        self.bgLayer:addChild(self.menuDesc1,2)
     end

	if free == 0 then
		self.lotteryOneBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",btnCallback,1,getlocal("daily_lotto_tip_2"),25)
		self.lotteryTenBtn:setEnabled(false)
		self.vipBtn:setEnabled(false)
	else
		self.lotteryOneBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",btnCallback,1,getlocal("activity_equipSearch_subTitle_1"),25)
		self.lotteryTenBtn:setEnabled(true)
		if vipTotal>0 and vipHadNum>=vipTotal then
			 self.vipBtn:setEnabled(false)
		else
			self.vipBtn:setEnabled(true)
		end
	end

	self.lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
	local lotteryMenu=CCMenu:createWithItem(self.lotteryOneBtn)
	lotteryMenu:setPosition(leftPosX,btnY)
	lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-3)
	self.bgLayer:addChild(lotteryMenu,2)

  self:updataShenHe(acFeixutansuoVoApi:isToday()==false)
end
function acFeixutansuoTab1:updateVipNUm()
	local oneGems=acFeixutansuoVoApi:getLotteryOnceCost()--cfg.serverreward.gemCost
	local tenGems=acFeixutansuoVoApi:getLotteryTenCost()      --十次抽奖需要金币
	local vipCost = acFeixutansuoVoApi:getVipCost()
	local playerGems = playerVoApi:getGems()
	if oneGems>playerGems and self.gemsLabel1 then
		self.gemsLabel1:setColor(G_ColorRed)
	else
		self.gemsLabel1:setColor(G_ColorWhite)
	end
	if tenGems>playerGems and self.gemsLabel2 then
		self.gemsLabel2:setColor(G_ColorRed)
	else
		self.gemsLabel2:setColor(G_ColorWhite)
	end
	if vipCost>playerGems and self.gemsLabel3 then
		self.gemsLabel3:setColor(G_ColorRed)
	else
		self.gemsLabel3:setColor(G_ColorWhite)
	end
	if self.vipNum then
		local vipTotal = acFeixutansuoVoApi:getVipTansuoTotal()
		local vipHadNum = acFeixutansuoVoApi:getVipHadTansuoNum()
		self.vipNum:setString("("..getlocal("scheduleChapter",{vipHadNum,vipTotal})..")")
	end
end

function acFeixutansuoTab1:updateShowTv()
	self.rewardList = acFeixutansuoVoApi:getRewardList()
	if self.rewardList == nil then
		do return end
	end

	if SizeOfTable(self.rewardList)<=0 then
		self.noTansuoLb:setVisible(true)
	else
		self.noTansuoLb:setVisible(false)

		if self.tv1~=nil then
			self.tv1:reloadData()
		else

			local function callBack(...)

				return self:eventHandler1(...)
			end
			local hd= LuaEventHandler:createHandler(callBack)
		 	self.tv1=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.background:getContentSize().width-20,self.background:getContentSize().height-50),nil)
			self.tv1:setAnchorPoint(ccp(0,0))
			self.tv1:setPosition(ccp(10,10))
			self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
			self.tv1:setMaxDisToBottomOrTop(100)
			self.background:addChild(self.tv1,1)
		end
	end
end


function acFeixutansuoTab1:updateShowMap()
	local showIndex = acFeixutansuoVoApi:getShowCityID()
	for k,v in pairs(self.citySp) do
		if k == showIndex then
			tolua.cast(v.lockPointSp,"CCNode"):setVisible(false)
			tolua.cast(v.arrow,"CCNode"):setVisible(true)
		else
			tolua.cast(v.lockPointSp,"CCNode"):setVisible(true)
			tolua.cast(v.arrow,"CCNode"):setVisible(false)
		end
	end
end
function acFeixutansuoTab1:eventHandler1(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		if SizeOfTable(self.rewardList) >=10 then
			return 10
		else
			return SizeOfTable(self.rewardList)
		end
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(105,105)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local index = SizeOfTable(self.rewardList)-idx
	    local rewardCfg = self.rewardList[index]
	    local ptype = rewardCfg[1]
	    local pID = rewardCfg[2]
	    local num = rewardCfg[3]
	    local award = {}
	    local name,pic,desc,id,index,eType,equipId=getItem(pID,ptype)
	    award={name=name,num=num,pic=pic,desc=desc,id=id,type=ptype,index=index,key=pID,eType=eType,equipId=equipId}
	    if award then
           local icon,iconScale = G_getItemIcon(award,100,true,self.layerNum,nil,self.tv1)
            icon:setTouchPriority(-(self.layerNum-1)*20-5)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(10,50)
            cell:addChild(icon)

            local num = GetTTFLabel("x"..award.num,25/iconScale)
            num:setAnchorPoint(ccp(1,0))
            num:setPosition(icon:getContentSize().width-10,10)
            icon:addChild(num)
	    end
    
		
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end
function acFeixutansuoTab1:startbattle()
  local battleStr=acFeixutansuoVoApi:returnTankData()
  if battleStr and type(battleStr)=="table" and SizeOfTable(battleStr)>0 then
    local report=G_Json.decode(battleStr)
    local isAttacker=true
    local data={data={report=report},isAttacker=isAttacker,isReport=true}
    battleScene:initData(data)
  end
end

function acFeixutansuoTab1:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acFeixutansuoVoApi.name)
        local reward = FormatItem(rewardData)[1]
        local specialReward=G_getShenHeAward_special(acFeixutansuoVoApi.name)
        self.btnLab1=getlocal("sh_feixutansuo_btn_lb0",{reward.name,1})
        self.btnLab11=getlocal("sh_feixutansuo_btn_lb1")
        self.btnLab2=getlocal("sh_feixutansuo_btn_lb0",{reward.name,10})
        self.btnLab22=getlocal("sh_feixutansuo_btn_lb2")
        self.btnLab3=getlocal("sh_feixutansuo_btn_lb0",{specialReward.name,specialReward.num})
        self.btnLab33=getlocal("sh_feixutansuo_btn_lb3")
        -- self.shenheLb=getlocal("sh_active_junshijiangtan_shenHeDesc",{reward.name})
        local cost=acFeixutansuoVoApi:getLotteryOnceCost()
        self.tabStr = {"\n",getlocal("sh_activity_feixutansuo_tab1_tip7"),"\n",getlocal("sh_activity_feixutansuo_tab1_tip6"),"\n",getlocal("sh_activity_feixutansuo_tab1_tip5",{reward.name}),"\n",getlocal("sh_activity_feixutansuo_tab1_tip4",{specialReward.num,specialReward.name}),"\n",getlocal("sh_activity_feixutansuo_tab1_tip3",{reward.name}),"\n",getlocal("activity_feixutansuo_tab1_tip2"),"\n",getlocal("sh_activity_feixutansuo_tab1_tip1",{reward.name}),"\n"}
        -- self.descStr=getlocal("sh_activity_junshijiangtan_desc",{reward.name})
    else
        self.btnLab1=""
        self.btnLab11=""
        self.btnLab2=""
        self.btnLab22=""
        self.btnLab3=""
        self.btnLab33=""
        -- self.shenheLb=""
        self.tabStr = {"\n",getlocal("activity_feixutansuo_tab1_tip6"),"\n",getlocal("activity_feixutansuo_tab1_tip5"),"\n",getlocal("activity_feixutansuo_tab1_tip4"),"\n",getlocal("activity_feixutansuo_tab1_tip3"),"\n",getlocal("activity_feixutansuo_tab1_tip2"),"\n",getlocal("activity_feixutansuo_tab1_tip1"),"\n"}
        -- self.descStr=getlocal("activity_junshijiangtan_desc")
    end
end

function acFeixutansuoTab1:updataShenHe(isFree)
    if base.harmonyversion==1 then
        self.lotteryOneBtn:setVisible(false)
        self.lotteryTenBtn:setVisible(false)
        self.vipBtn:setVisible(false)

        self.menuDesc1:setVisible(true)
        self.menuDesc2:setVisible(true)
        self.menuDesc3:setVisible(true)

        self.shBtn1:updata(isFree,0)
        self.shBtn2:setEnabled(not isFree)
        self.shBtn3:setEnabled(not isFree)
    else
        self.lotteryOneBtn:setVisible(true)
        self.lotteryTenBtn:setVisible(true)
        self.vipBtn:setVisible(true)

        self.menuDesc1:setVisible(false)
        self.menuDesc2:setVisible(false)
        self.menuDesc3:setVisible(false)
    end

    
end

function acFeixutansuoTab1:tick()
	local today=acFeixutansuoVoApi:isToday()
	if self.isToday~=today then
		acFeixutansuoVoApi:updateVipHadTansuoNum()
		self:updateVipNUm()
		self:updateShowBtn()
		self.isToday=today
	end
end
function acFeixutansuoTab1:dispose()
	--self.tv1 = nil
end

acAllianceshareTab1={}

function acAllianceshareTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
	self.fastTickIndex=nil
	return nc
end

function acAllianceshareTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	
	self:initTitle()
    self:initTableView()
	return self.bgLayer
end

function acAllianceshareTab1:initTitle()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create("public/allianceshare_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(backSprie)

    local maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
    maskSp:setContentSize(CCSizeMake(640,backSprie:getContentSize().height))
    maskSp:setPosition(ccp(G_VisibleSizeWidth*0.5,backSprie:getPositionY()))
    maskSp:setAnchorPoint(ccp(0.5,1))
    maskSp:setOpacity(0)
    maskSp:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(maskSp)

    local lineSp1=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp1:setAnchorPoint(ccp(0.5,0.5))
    lineSp1:setScaleX((G_VisibleSizeWidth-50)/lineSp1:getContentSize().width)
    lineSp1:setPosition(ccp(G_VisibleSizeWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+2))
    self.bgLayer:addChild(lineSp1,1)

    local sy=titileH
    local addH=5
    local titleW = G_VisibleSizeWidth-40
    local titileH = 170
    -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    -- backSprie:setAnchorPoint(ccp(0,1))
    -- backSprie:setContentSize(CCSizeMake(titleW, titileH))
    -- backSprie:setPosition(ccp(20, G_VisibleSizeHeight-180))
    -- self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(10, 150))
    backSprie:addChild(timeTime,3)
    local vo = acAllianceshareVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0,1))
      timeLb:setPosition(timeTime:getPositionX(), 120)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellowPro)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,90),getlocal("ac_allianceshare_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_allianceshare_info5"),getlocal("ac_allianceshare_info4"),getlocal("ac_allianceshare_info3"),getlocal("ac_allianceshare_info2"),getlocal("ac_allianceshare_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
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

function acAllianceshareTab1:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-415),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

 function acAllianceshareTab1:eventHandler(handler,fn,idx,cel)
 	local vo=acAllianceshareVoApi:getAcVo()
  	local cellHeght = 200
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(vo.infoTb)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local info=vo.infoTb[idx+1]
    local award=FormatItem(info.gift)
    local shareNum=info.gift
    local cost=info.cost
    local pool=info.pool
    local drawNum=vo.drawNumTb[idx+1]
    local sx=20

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cellHeght-5))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,cellHeght/2))
    -- backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=20
    end

    local titleBkg = LuaCCSprite:createWithSpriteFrameName("allianceshare_tb"..((idx+1)%5)..".png",function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    -- titleBkg:setTouchPriority(-(self.layerNum-1)*20-4);
    titleBkg:setPosition(0,backSprie:getContentSize().height-10)
    backSprie:addChild(titleBkg)

    local titleLb=GetTTFLabel(getlocal("ac_allianceshare_lab1",{cost}),cmSize)
    titleLb:setAnchorPoint(ccp(0, 0.5))
    titleLb:setColor(ccc3(254,246,206))
    titleLb:setPosition(ccp(10, titleBkg:getContentSize().height*0.5+2))
    titleBkg:addChild(titleLb)

    local lb1=GetTTFLabel(getlocal("ac_allianceshare_lab2"),cmSize-2)
    lb1:setAnchorPoint(ccp(0.5, 1))
    lb1:setColor(ccc3(243,209,92))
    lb1:setPosition(ccp(150, cellHeght-65))
    backSprie:addChild(lb1)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k,v in pairs(award) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v,80,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(sx+(k-1)*90,20)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v.num),25)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
    end

    local lb2=GetTTFLabel(getlocal("ac_allianceshare_lab3"),cmSize-2)
    lb2:setAnchorPoint(ccp(0.5, 1))
    lb2:setColor(ccc3(101,227,254))
    lb2:setPosition(ccp(360, cellHeght-65))
    backSprie:addChild(lb2)

    local function showListHandler()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            -- return true
        else
            do return end
        end
        G_showReward(pool,self.layerNum,CCSizeMake(600,600))
    end
    local giftBkgSp = LuaCCSprite:createWithSpriteFrameName("allianceshare_sitembkg"..((idx+1)%5)..".png",showListHandler)
    giftBkgSp:setAnchorPoint(ccp(0,0))
    giftBkgSp:setScale(0.9)
    giftBkgSp:setTouchPriority(-(self.layerNum-1)*20-2);
    giftBkgSp:setPosition(310,10)
    backSprie:addChild(giftBkgSp)

    
    local giftItem=acAllianceshareVoApi:getBigReward(idx+1)
    local giftSp = G_getItemIcon(giftItem,80,false,self.layerNum+1)
    giftSp:setAnchorPoint(ccp(0.5,0.5))
    giftSp:setPosition(giftBkgSp:getContentSize().width*0.5,giftBkgSp:getContentSize().height*0.5)
    giftBkgSp:addChild(giftSp,2)

    local function payHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        end
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            -- return true
        else
            do return end
        end
        local aid=playerVoApi:getPlayerAid()
        if aid==0 then
            local function buyGems()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("ac_allianceshare_lab13"),nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"),getlocal("cancel"))
        else
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end

    local function drawhandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                if sData.data.allianceshare then
                    acAllianceshareVoApi:updateData(sData.data.allianceshare)
                end
                local award={}
                for k,v in pairs(sData.data.reward) do
                    local obj=FormatItem(v)[1]
                    table.insert(award,obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                end
                G_showRewardTip(award,true)
                self:updateUI()
            end
        end
        socketHelper:allianceshare_creward(tag,realSwitchSubTab)
    end

    local clkHandler
    local btnStr
    if drawNum>0 then
    	btnStr=getlocal("superEquipLimit_tab1_drawBtn")
    	clkHandler=drawhandler
    else
    	btnStr=getlocal("recharge")
    	clkHandler=payHandler
    end

    local buyItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",clkHandler,idx+1,btnStr,25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,20))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if drawNum>0 then
      local lb3=GetTTFLabel(getlocal("ac_allianceshare_lab4",{drawNum}),cmSize-2)
      lb3:setAnchorPoint(ccp(0.5, 1))
      lb3:setPosition(ccp(backSprie:getContentSize().width-75, 110))
      backSprie:addChild(lb3)
    end

    cell:addChild(backSprie,1)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acAllianceshareTab1:updateUI()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acAllianceshareTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
end


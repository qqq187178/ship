acAllianceshareTab2={}

function acAllianceshareTab2:new(callFun)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil

	self.titleH=180
	self.itemH=60
	self.descHTb={}
	self.expandIdx={}
	self.callFun=callFun
	if G_isPressedPkg()==false then
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end
	return nc
end

function acAllianceshareTab2:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	
	self:initTableView()
  	return self.bgLayer
end

function acAllianceshareTab2:initTableView()
  	local vo=acAllianceshareVoApi:getAcVo()
    self.cellNum=math.max(SizeOfTable(vo.list),3)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-200),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-60,200),getlocal("ac_allianceshare_lab5"),30,kCCTextAlignmentCenter)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0.5))
    desLabel:setPosition(ccp(30, G_VisibleSizeHeight*0.5-100))
    self.desLabel=desLabel
    self.bgLayer:addChild(desLabel)

    local desLabel2 = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-60,200),getlocal("ac_allianceshare_lab6"),30,kCCTextAlignmentCenter)
    desLabel2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel2:setMaxDisToBottomOrTop(70)
    desLabel2:setAnchorPoint(ccp(0,0.5))
    desLabel2:setPosition(ccp(30, G_VisibleSizeHeight*0.5-100))
    self.desLabel2=desLabel2
    self.bgLayer:addChild(desLabel2)

    self:updateUI()
end

 function acAllianceshareTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
  	return self.cellNum+1
  elseif fn=="tableCellSizeForIndex" then
  	local tmpSize=CCSizeMake(G_VisibleSizeWidth-60, self.titleH)
  	local vo=acAllianceshareVoApi:getAcVo()
  	local len=SizeOfTable(vo.list)
    if idx<len then
	  	local id=vo.list[idx+1][6]
	    local cellH=self.expandIdx[id]~=nil and self.descHTb[id] or self.titleH
		tmpSize=CCSizeMake(G_VisibleSizeWidth-60, cellH)
	end
    return tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local vo=acAllianceshareVoApi:getAcVo()
    local len=SizeOfTable(vo.list)
    if idx<len then
  		local id=vo.list[idx+1][6]
    	local cellH=self.expandIdx[id]~=nil and self.descHTb[id] or self.titleH
	    self:getCell(cell,idx,cellH)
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

function acAllianceshareTab2:getCell(cell,idx,bkgH)
	local vo=acAllianceshareVoApi:getAcVo()
	local info=vo.list[idx+1]
	local bkgW=G_VisibleSizeWidth-60

	cell:setContentSize(CCSizeMake(bkgW, bkgH))

	local function clkHandler(hd,fn,tag)
		if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            -- return true
        else
            do return end
        end
		local function realSwitchSubTab(fn,data)
	        local ret,sData=base:checkServerData(data)
	        if ret==true and sData.data then
	            acAllianceshareVoApi:updateData(sData.data)

	            local vo=acAllianceshareVoApi:getAcVo()
			    local info=sData.data.ginfo.ulist
			    local len=SizeOfTable(info)
			    local id=vo.list[idx+1][6]
			    self.descHTb[id]=60+self.titleH+len*self.itemH
			    vo.list[idx+1][4]=tonumber(sData.data.ginfo.left)

		        PlayEffect(audioCfg.mouseClick)
		        if self.expandIdx[id]==nil then
		        	print("open.....")
		            self.expandIdx[id]=id
		            self.tv:openByCellIndex(tag-1000,self.titleH)

		            local recordPoint=self.tv:getRecordPoint()
					self.tv:reloadData()
					recordPoint.y=recordPoint.y-(self.descHTb[id]-self.titleH)
					self.tv:recoverToRecordPoint(recordPoint)
		        else
		        	print("close.....")
		            self.expandIdx[id]=nil
		            self.tv:closeByCellIndex(tag-1000,self.descHTb[id])
		        end
	        end
	    end
	    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	    	socketHelper:allianceshare_view(info[6],realSwitchSubTab)
		end
	end

	local sy=bkgH-20
	local smallTitleH=70
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newRankSelfItemBg.png",CCRect(20,20,10,10),clkHandler)
    backSprie:setContentSize(CCSizeMake(bkgW,smallTitleH))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setTag(1000+idx)
    backSprie:setPosition(ccp(bkgW*0.5,sy))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(backSprie,2)
    sy=sy-smallTitleH+10

    local id=vo.list[idx+1][6]
    local plusStr="allianceshare_plus.png"
    if bkgH==self.descHTb[id] then
    	plusStr="allianceshare_min.png"
    end
    local plusSp = LuaCCSprite:createWithSpriteFrameName(plusStr,function()end)
    plusSp:setAnchorPoint(ccp(1,1))
    plusSp:setPosition(bkgW-10,smallTitleH-10)
    backSprie:addChild(plusSp)

    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=16
    end
    local titleLb=GetTTFLabel(info[2],cmSize)
    titleLb:setAnchorPoint(ccp(0, 0.5))
    titleLb:setColor(G_ColorGreenNew)
    titleLb:setPosition(ccp(10, backSprie:getContentSize().height*0.5))
    backSprie:addChild(titleLb)

    local cost=vo.infoTb[info[3]].cost
    local titleLb2=GetTTFLabel(getlocal("ac_allianceshare_lab14",{cost,info[5]-info[4],info[5]}),cmSize)
    titleLb2:setAnchorPoint(ccp(0, 0.5))
    titleLb2:setColor(G_ColorYellow)
    titleLb2:setPosition(ccp(titleLb:getContentSize().width+10, backSprie:getContentSize().height*0.5))
    backSprie:addChild(titleLb2)

    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="nl" or (G_getCurChoseLanguage()=="en" and (G_curPlatName()=="0" or G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047")) then
    	titleLb2:setPosition(ccp(10, backSprie:getContentSize().height*0.5))
    	titleLb:setPosition(ccp(titleLb2:getContentSize().width+20, backSprie:getContentSize().height*0.5))
    end 

    local sbkgH=bkgH-smallTitleH
	local sBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
    sBkg:setContentSize(CCSizeMake(bkgW-20,sbkgH))
    sBkg:setAnchorPoint(ccp(0.5,1))
    sBkg:setTag(2)
    sBkg:setPosition(ccp(bkgW*0.5,sy))
    cell:addChild(sBkg)
    sy=sy-smallTitleH

	local vo=acAllianceshareVoApi:getAcVo()
    local data=vo.list[idx+1]

    local function goHandler(tag,object)
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)

		if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            -- return true
        else
            do return end
        end
		
		if self.callFun then
			self:callFun()
		end
	end

    local goBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",goHandler,1,getlocal("ac_allianceshare_lab9"),25)
	goBtn:setAnchorPoint(ccp(0.5,0))
	goBtn:setScale(0.8)
	local goMenu=CCMenu:createWithItem(goBtn);
	goMenu:setTouchPriority(-(self.layerNum-1)*20-2);
	goMenu:setPosition(ccp(bkgW*0.25,20))
	sBkg:addChild(goMenu)

	local function drawHandler(tag,object)
		if G_checkClickEnable()==false then
		    do
		        return
		    end
		else
		    base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
		end
		PlayEffect(audioCfg.mouseClick)
		if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            -- return true
        else
            do return end
        end
		
		local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
            	acAllianceshareVoApi:updateData(sData.data)
                local award = FormatItem(sData.data.reward[1],true)
                for k,v in pairs(award) do
                  G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                end
                G_showRewardTip(award,true)

	            local vo=acAllianceshareVoApi:getAcVo()
			    local info=sData.data.ginfo.ulist
			    local len=SizeOfTable(info)
			    local id=vo.list[idx+1][6]
			    self.descHTb[id]=60+self.titleH+len*self.itemH

                vo.list[idx+1][7]=1
                vo.list[idx+1][4]=tonumber(sData.data.ginfo.left)
                self:updateUI()
            end
        end
        local id=vo.list[idx+1][6]
        socketHelper:allianceshare_getreward(id,realSwitchSubTab)
	end

    local drawBtn=GetButtonItem("allianceshare_green.png","allianceshare_green2.png","allianceshare_green2.png",drawHandler,1,getlocal("superEquipLimit_tab1_drawBtn"),20)
	drawBtn:setAnchorPoint(ccp(0.5,0))
	-- drawBtn:setScale(0.8)
	local drawMenu=CCMenu:createWithItem(drawBtn);
	drawMenu:setTouchPriority(-(self.layerNum-1)*20-2);
	drawMenu:setPosition(ccp(bkgW*0.75-20,20))
	sBkg:addChild(drawMenu)

	if playerVoApi:getUid()==info[1] then
        titleLb:setString(getlocal("ac_allianceshare_lab15"))
        titleLb2:setPosition(ccp(titleLb:getContentSize().width+10, backSprie:getContentSize().height*0.5))
        
        if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="nl" or (G_getCurChoseLanguage()=="en" and (G_curPlatName()=="0" or G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047")) then
	    	titleLb2:setPosition(ccp(10, backSprie:getContentSize().height*0.5))
	    	titleLb:setPosition(ccp(titleLb2:getContentSize().width+20, backSprie:getContentSize().height*0.5))
	    end 
    end

	if data[4]==0 or data[7]==1 or playerVoApi:getUid()==info[1] then
        drawBtn:setVisible(false)
    	goMenu:setPosition(ccp(bkgW*0.5-10,20))
    else
        drawBtn:setVisible(true)
    end
    local id=vo.list[idx+1][6]
    if bkgH==self.descHTb[id] then
    	if not vo.drawInfoTb[id] then
    		do return end
    	end

    	local sy2=sbkgH-35
	    local maxPro=data[5]
	    local curPro=data[5]-data[4]
	    local percentStr=curPro.."/"..maxPro
	    local per=(curPro/maxPro)*100

	    AddProgramTimer(sBkg,ccp(bkgW*0.5,sy2-10),11,12,percentStr,"player_barBgGreen.png","player_barGreen.png",13,1,1)
	    local timerSpriteLv=tolua.cast(sBkg:getChildByTag(11),"CCProgressTimer")
	    timerSpriteLv:setPercentage(per)
	    progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
	    local loadingBarBg = tolua.cast(sBkg:getChildByTag(13),"CCSprite")
	    sy2=sy2-50

	    timerSpriteLv:setScaleX(1.6)
	    progressLb:setScaleX(0.6)
	    loadingBarBg:setScaleX(1.6)
	    timerSpriteLv:setScaleY(1.3)
	    progressLb:setScaleY(0.8)
	    loadingBarBg:setScaleY(1.3)

    	self:getSelectCell(sBkg,idx,sy2)
    end
end

function acAllianceshareTab2:getSelectCell(sBkg,idx,sy)
	local vo=acAllianceshareVoApi:getAcVo()
    local id=vo.list[idx+1][6]
    local infoTb=vo.drawInfoTb[id].ulist
    local fsize=20
    if G_isLongLanguage() then
    	fsize=16
    end

    for k,v in pairs(infoTb) do
    	local smallBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
	    smallBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-100,self.itemH))
	    smallBkg:setAnchorPoint(ccp(0.5,1))
	    -- smallBkg:setOpacity(0)
	    smallBkg:setPosition(ccp(sBkg:getContentSize().width*0.5,sy-(k-1)*self.itemH))
	    sBkg:addChild(smallBkg)

	    local mx=20
	    local my=smallBkg:getPositionY()-self.itemH*0.5
	    local award=FormatItem(v[3][1])[1]

	    local lb_idx=GetTTFLabel(k,fsize)
	    lb_idx:setAnchorPoint(ccp(0.5, 0.5))
	    lb_idx:setPosition(ccp(15+mx, my))
	    sBkg:addChild(lb_idx)

	    local lb_playerName=GetTTFLabel(v[2],fsize)
	    lb_playerName:setAnchorPoint(ccp(0.5, 0.5))
	    lb_playerName:setPosition(ccp(100+mx, my))
	    sBkg:addChild(lb_playerName)

	    local lb_desc=GetTTFLabel(getlocal("ac_allianceshare_lab8"),fsize)
	    lb_desc:setAnchorPoint(ccp(0.5, 0.5))
	    lb_desc:setPosition(ccp(230+mx, my))
	    sBkg:addChild(lb_desc)

	    local lb_itemName=GetTTFLabelWrap(award.name,fsize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    lb_itemName:setAnchorPoint(ccp(0.5, 0.5))
	    lb_itemName:setPosition(ccp(400+mx, my))
	    sBkg:addChild(lb_itemName)

		local info=vo.list[idx+1]
	    local ibgIcon = LuaCCSprite:createWithSpriteFrameName("allianceshare_hotIcon.png",function()end)
	    ibgIcon:setAnchorPoint(ccp(0.5, 0.5))
	    ibgIcon:setPosition(ccp(520+mx, my))
	    sBkg:addChild(ibgIcon)
	    local isBigReward=acAllianceshareVoApi:isBigReward(award)
	    ibgIcon:setVisible(isBigReward)
	end
end

function acAllianceshareTab2:updateUI()
	print("updata2.....")
    local vo=acAllianceshareVoApi:getAcVo()
    if SizeOfTable(vo.list)<1 then
    	if playerVoApi:getPlayerAid()==0 then
    		self.desLabel:setVisible(true)
    		self.desLabel2:setVisible(false)
    	else
    		self.desLabel:setVisible(false)
    		self.desLabel2:setVisible(true)
    	end
	else
		self.desLabel:setVisible(false)
		self.desLabel2:setVisible(false)
		if self.tv then
			local vo=acAllianceshareVoApi:getAcVo()
    		self.cellNum=math.max(SizeOfTable(vo.list),3)
			local recordPoint=self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
	    end
    end
end

function acAllianceshareTab2:dispose()
	self.expandIdx={}
end


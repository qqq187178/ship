allianceHelpTab2={}

function allianceHelpTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	-- self.cellHeight1=320
	-- self.cellHeight2=200
	self.cellHeight=160
	self.curIndex=2
	self.noRecordLb=nil
	self.callbackNum=0

	return nc
end

function allianceHelpTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTableView()
	return self.bgLayer
end

function allianceHelpTab2:initTableView()
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,self.bgLayer:getContentSize().height-210-80),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(9,40+80))
	self.tv:setMaxDisToBottomOrTop(120)
	self.bgLayer:addChild(self.tv)

	self.noRecordLb = GetTTFLabelWrap(getlocal("alliance_help_no_myHelp"),G_t5,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRecordLb:setAnchorPoint(ccp(0.5,0.5))
    self.noRecordLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(self.noRecordLb,1)
    -- self.noRecordLb:setColor(G_ColorYellowPro)
    local num=SizeOfTable(allianceHelpVoApi:getList(self.curIndex))
	if num and num>0 then
		self.noRecordLb:setVisible(false)
	else
		self.noRecordLb:setVisible(true)
	end

	-- local function helpAllHandler(tag,object)
	-- 	if G_checkClickEnable()==false then
 --            do
 --                return
 --            end
 --        else
 --            base.setWaitTime=G_getCurDeviceMillTime()
 --        end
 --        PlayEffect(audioCfg.mouseClick)
	-- end
	-- local scale=1
	-- self.helpAllBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",helpAllHandler,nil,getlocal("alliance_help_all"),25,11)
	-- self.helpAllBtn:setScale(scale)
	-- local rewardMenu=CCMenu:createWithItem(self.helpAllBtn)
	-- rewardMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,70))
	-- rewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	-- self.bgLayer:addChild(rewardMenu)
end

function allianceHelpTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=SizeOfTable(allianceHelpVoApi:getList(self.curIndex))
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize = CCSizeMake(622,self.cellHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellWidth=622
		local cellHeight=self.cellHeight
		local bgWidth=622
		local bgHeight=cellHeight-5
		local capInSet = CCRect(10, 10, 1, 1)
		local function touch()
		end
		local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",capInSet,touch)
        backSprie:setContentSize(CCSizeMake(bgWidth,bgHeight))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5,1))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		backSprie:setPosition(ccp(cellWidth/2,cellHeight-5))
		cell:addChild(backSprie)

		local list=allianceHelpVoApi:getList(self.curIndex)
		local hvo=list[idx+1]
		local name=hvo.name--"name"..(idx+1)
		-- local pic=hvo.pic--playerVoApi:getPic()
		-- local personPhotoName=playerVoApi:getPersonPhotoName(pic)
		-- local playerPic = playerVoApi:GetPlayerBgIcon(personPhotoName)
  --       playerPic:setPosition(ccp(50,bgHeight/2))
		-- backSprie:addChild(playerPic,1)

		local scale=0.9
		local level=hvo.level
		local hPoint=hvo.num
		local maxPoint=hvo.maxNum
		local targetName=""
		local hType=hvo.hType
		local iconStr
		if hType=="techs" then
			local tid=hvo.tid
			if tid then
				tid=(tonumber(tid) or tonumber(RemoveFirstChar(tid)))
				if techCfg[tid] then
					if techCfg[tid].name then
						targetName=getlocal(techCfg[tid].name)
					end
					iconStr=techCfg[tid].icon
				end
			end
		else
			local bType=hvo.bType
			if bType then
				bType=(tonumber(bType) or tonumber(RemoveFirstChar(bType)))
				if buildingCfg[bType] then
					if buildingCfg[bType].buildName then
						targetName=getlocal(buildingCfg[bType].buildName)
					end
					iconStr=buildingCfg[bType].style
					if bType == 7 then
					    -- if base.worldCupSwitch == 1 then
					    --     iconStr = "worldCup_zhu_ji_di.png"
					    -- else
                            local iconPic = baseSkinVoApi:getUseBuildingPic()
			                if iconPic then
			                  iconStr = iconPic
			                end
					    -- end
				    end
				end
			end
		end
		if iconStr then
			local icon=CCSprite:createWithSpriteFrameName(iconStr)
			if icon then
				icon:setPosition(ccp(50,bgHeight/2))
				backSprie:addChild(icon,1)
				icon:setScale(100/G_getW(icon))
			end
		end	

		local per = hPoint/maxPoint*100
		-- local percentStr = hPoint.."/"..maxPoint
		local percentStr = getlocal("alliance_help_schedule",{hPoint,maxPoint})
		AddProgramTimer(backSprie,ccp(100+352*scale/2,30),101,201,percentStr,"skillBg.png","skillBar.png",301,nil,nil,nil,20)
	    local timerSpriteLv = backSprie:getChildByTag(101)
	    -- print("timerSpriteLv:getContentSize().width",timerSpriteLv:getContentSize().width)
		timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
		timerSpriteLv:setPercentage(per)
		timerSpriteLv:setScaleX(scale)
		local bg = backSprie:getChildByTag(301)
		bg:setScaleX(scale)
		local lb = timerSpriteLv:getChildByTag(201)
		lb:setScaleX(1/scale)

		local nameLb=GetTTFLabel(name,G_t4)
		nameLb:setAnchorPoint(ccp(0,0.5))
		nameLb:setPosition(ccp(100,bgHeight-35))
		backSprie:addChild(nameLb,1)

		-- local desc=getlocal("alliance_help_desc",{targetName,level})
		local desc=getlocal("buildNameAndLevel",{targetName,level})
		-- desc="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
		local descLb=GetTTFLabelWrap(desc,G_t11,CCSizeMake(cellWidth-250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		descLb:setAnchorPoint(ccp(0,0.5))
		descLb:setPosition(ccp(100,bgHeight/2))
		-- descLb:setPosition(ccp(100,bgHeight/2+40))
		backSprie:addChild(descLb,1)

		-- local function helpHandler(tag,object)
		-- 	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		-- 		if G_checkClickEnable()==false then
		--             do
		--                 return
		--             end
		--         else
		--             base.setWaitTime=G_getCurDeviceMillTime()
		--         end
		--         PlayEffect(audioCfg.mouseClick)

		--     end
		-- end
		-- local scale=0.8
		-- local helpItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",helpHandler,nil,getlocal("help"),25,11)
		-- helpItem:setScale(scale)
		-- local helpMenu=CCMenu:createWithItem(helpItem)
		-- helpMenu:setPosition(ccp(cellWidth-80,bgHeight/2))
		-- helpMenu:setTouchPriority(-(self.layerNum-1)*20-2)
		-- cell:addChild(helpMenu,2)

		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function allianceHelpTab2:doUserHandler()
    if self.noRecordLb then
		local num=SizeOfTable(allianceHelpVoApi:getList(self.curIndex))
		if num and num>0 then
			self.noRecordLb:setVisible(false)
		else
			self.noRecordLb:setVisible(true)
		end
	end
end

function allianceHelpTab2:tick()
	if self == nil or self.bgLayer == nil then
		do return end
	end
	if tolua.cast(self.bgLayer, "CCLayer") == nil then
		do return end
	end
	local flag=allianceHelpVoApi:getFlag(self.curIndex)
    -- local detailExpireTime=serverWarPersonalVoApi:getDetailExpireTime()
    -- if (self.callbackNum<3 and ((detailExpireTime and detailExpireTime>0 and base.serverTime>=detailExpireTime) or flag==-1)) then
    if self.callbackNum<1 and flag==-1 then
        local function callback()
        	if self == nil or self.bgLayer == nil then
				do return end
			end
			if tolua.cast(self.bgLayer, "CCLayer") == nil then
				do return end
			end
            self:doUserHandler()
            if self and self.tv then
            	local recordPoint=self.tv:getRecordPoint()
				self.tv:reloadData()
				self.tv:recoverToRecordPoint(recordPoint)
            end
            self.callbackNum=0
        end
        allianceHelpVoApi:formatData(self.curIndex,callback)
        self.callbackNum=self.callbackNum+1
    elseif flag==0 then
        self:doUserHandler()
        if self and self.tv then
            local recordPoint=self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
        end
        allianceHelpVoApi:setFlag(self.curIndex,1)
    end
end

function allianceHelpTab2:dispose()
	self.bgLayer:removeFromParentAndCleanup(true)
	self.bgLayer=nil
	self.layerNum=nil
	-- self.cellHeight1=nil
	-- self.cellHeight2=nil
	self.cellHeight=nil
	self.curIndex=nil
	self.noRecordLb=nil
	self.callbackNum=0
end
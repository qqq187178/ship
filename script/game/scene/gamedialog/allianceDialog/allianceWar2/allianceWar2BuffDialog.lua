allianceWar2BuffDialog=newSmallDialog:new()

function allianceWar2BuffDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.cellHeight=140
	self.isEnd=false
	-- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("allianceWar/warMap.plist")

	base:addNeedRefresh(self)
	return nc
end

function allianceWar2BuffDialog:disposeOther()
	base:removeFromNeedRefresh(self)
    self.fundsLb=nil
	self.tv=nil
end

function allianceWar2BuffDialog:initOtherParams(params)
    if params then
        
    end
end

function allianceWar2BuffDialog:initContent()
	self.thisW = self.dialogWidth
	self.thisH = self.dialogHeight
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, self.thisH-30-100),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(0,30))
	self.tv:setMaxDisToBottomOrTop(30)
	self.bgLayer:addChild(self.tv)

	local gems=playerVoApi:getGems()
	self.fundsLb = G_addLb(self.bgLayer, ccp(50, self.thisH-70), gems, 22, {anchorCcp=ccp(0, 0.5)})

	local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
    goldIcon:setPosition(30, self.thisH-70);
	self.bgLayer:addChild(goldIcon)
end


function allianceWar2BuffDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return SizeOfTable(allianceWar2Cfg.buffSkill)
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(self.thisW,self.cellHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local function onBuyBuff(tag,object)
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
			    if G_checkClickEnable()==false then
			        do
			            return
			        end
			    else
			        base.setWaitTime=G_getCurDeviceMillTime()
			    end
			    if(tag and tag>0)then
					-- self:showBuyBuffConfirm("b"..tag,tag)
					if allianceWar2VoApi:isHasSetFleet()==false then
						smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceWar2_bufferTip"),nil,self.layerNum+1,nil)
						return
					end

					require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/allianceWar2BuffBuySD"
					local td = allianceWar2BuffBuySD:new()
			        local params = {width = 540, height = 400, layerNum = self.layerNum+1, titleStr = getlocal("upgradeBuild"), tidx=tag, jpgBg=true, upFun=function()
			        	self:refreshTv()
			        end}
			        td:init(params)
				end
			end
			
		end
		local buffID = "b"..(idx + 1)
		local cellBg=G_addSp(cell, ccp(self.thisW*0.5, self.cellHeight), "allianceWarNew_tech_cellBkg.png", {anchorCcp=ccp(0.5,1)})
		G_addSp(cell, ccp(30, self.cellHeight*0.5+2), allianceWar2Cfg.buffSkill[buffID]["icon"], {anchorCcp=ccp(0,0.5), scale=0.9})

		local cfg=allianceWar2Cfg.buffSkill[buffID]
		local buffLv=tonumber(allianceWar2VoApi:getBattlefieldUser()[buffID])
		local nameLb=G_addLb(cellBg, ccp(120, self.cellHeight-25), getlocal("buff"..idx+1 .. "Name"), 20, {anchorCcp=ccp(0, 1), fColor=G_ColorBlue})
		local lvLb=G_addLb(cellBg, ccp(120+G_getW(nameLb)+5, self.cellHeight-25), getlocal(buffLv.."/"..cfg.maxLv), 20, {anchorCcp=ccp(0, 1)})
		local descLb=G_addWrapLb(cellBg, ccp(120, 50), getlocal(allianceWar2Cfg.buffSkill[buffID]["des"]), 18, 260, {anchorCcp=ccp(0, 0.5)})

		local btnDes=getlocal("upgradeBuild")
		if(buffLv>=cfg.maxLv)then
			btnDes=getlocal("alliance_lvmax")
		end
		local buyItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onBuyBuff,idx + 1,btnDes,22)
		buyItem:setScale(0.8)
		local buyBtn=CCMenu:createWithItem(buyItem)
		buyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
		buyBtn:setPosition(450,self.cellHeight*0.5)
		cellBg:addChild(buyBtn)
		if(buffLv>=cfg.maxLv)then
			buyItem:setEnabled(false)
		end
		local isEnd=allianceWar2VoApi:getIsEnd()
		if isEnd then
			buyItem:setEnabled(false)
		end
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	elseif fn=="ccScrollEnable" then
	end
end

function allianceWar2BuffDialog:tick()
	if self.isEnd then
		return
	end
	if allianceWar2VoApi:getIsEnd() then
		self.isEnd=allianceWar2VoApi:getIsEnd()
		self:refreshTv()
	end
end



function allianceWar2BuffDialog:refreshTv()
	if self.tv then
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
	if self.fundsLb then
		local gems=playerVoApi:getGems()
		self.fundsLb:setString(gems)
	end
	
end


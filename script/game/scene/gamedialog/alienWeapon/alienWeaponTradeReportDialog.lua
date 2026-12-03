alienWeaponTradeReportDialog=commonDialog:new() -- 护航任务战报列表界面

function alienWeaponTradeReportDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	nc.parentDialog = parent
	nc.normalHeight=120
	nc.tv = nil
	nc.tvHeight=nil
	nc.canClick=false
	nc.mailClick=0
	nc.noEmailLabel=nil
    nc.bgLayer=nil
    nc.layerNum=nil

	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponTradeReportDetailDialog"
    return nc
end

--设置对话框里的tableView
function alienWeaponTradeReportDialog:initTableView()
	self.tvWidth=G_VisibleSizeWidth-30
	self.tvHeight=self.bgLayer:getContentSize().height-100-110

	self.panelLineBg:setContentSize(CCSizeMake(self.tvWidth,self.tvHeight+10))
	self.panelLineBg:setAnchorPoint(ccp(0.5,0))
	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,105))
	self.panelLineBg:setVisible(true)
	
	self.noEmailLabel=GetTTFLabel(getlocal("alliance_war_no_record"),G_t5)
	self.noEmailLabel:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
	-- self.noEmailLabel:setColor(G_ColorGray)
	self.bgLayer:addChild(self.noEmailLabel,2)
	self.noEmailLabel:setVisible(false)

	local function getlogCallback()
    	self:initTv()
        if alienWeaponTradeReportVoApi:getNum()==0 and self.noEmailLabel then
			self.noEmailLabel:setVisible(true)
		end
		if self.readAllBtn then
			self.readAllBtn:setEnabled(alienWeaponTradeReportVoApi:getUnreadNum() > 0)
		end
		if self.removeAllBtn then
			self.removeAllBtn:setEnabled(alienWeaponTradeReportVoApi:getTotalNum() > 0)
		end
    end
    local isPage=nil
    local minrid,maxrid=0,0
    alienWeaponTradeReportVoApi:requestReportList(getlogCallback,isPage,minrid,maxrid)
end

function alienWeaponTradeReportDialog:initTv()
	if self.tv~=nil then
		self.tv:removeFromParentAndCleanup(true)
		self.tv = nil
	end
	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp((G_VisibleSizeWidth-self.tvWidth)/2,110))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienWeaponTradeReportDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=alienWeaponTradeReportVoApi:getNum()
		local hasMore=alienWeaponTradeReportVoApi:hasMore()
		if hasMore then
			num=num+1
		end
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.tvWidth-16,self.normalHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
		local hasMore=alienWeaponTradeReportVoApi:hasMore()
		local num=alienWeaponTradeReportVoApi:getNum()

		local rect = CCRect(0, 0, 50, 50);
		local capInSet = CCRect(20, 20, 10, 10);
		local function cellClick(hd,fn,idx)
			return self:cellClick(idx)
		end
		local backSprie
		if hasMore and idx==num then
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",capInSet,cellClick)
			backSprie:setContentSize(CCSizeMake(self.tvWidth-16,self.normalHeight-2))
			backSprie:ignoreAnchorPointForPosition(false)
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setTag(idx)
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
			backSprie:setPosition(ccp(8,0))
			cell:addChild(backSprie,1)
			
			local moreLabel=GetTTFLabel(getlocal("showMoreTen"),G_t11)
			moreLabel:setPosition(getCenterPoint(backSprie))
			backSprie:addChild(moreLabel,2)
			
			return cell
		end

		local list=alienWeaponTradeReportVoApi:getReportList()
		local reportVo=list[idx+1] or {}
		local time=reportVo.time
		local enemyName=reportVo.enemyName
		local isRead=reportVo.isRead
		local rankChange=reportVo.rankChange
		local isVictory=reportVo.isVictory
		local isAttacker=reportVo.type

		
		if isRead==1 then
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgRead.png",capInSet,cellClick)
		else
			backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgNoRead.png",capInSet,cellClick)
		end
		backSprie:setContentSize(CCSizeMake(self.tvWidth-16,self.normalHeight-2))
		backSprie:ignoreAnchorPointForPosition(false);
		backSprie:setAnchorPoint(ccp(0,0))
		backSprie:setTag(idx)
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(ccp(8,0))
		cell:addChild(backSprie,1)

		local bgWidth=backSprie:getContentSize().width
		local bgHeight=backSprie:getContentSize().height
		
		local emailIcon
		if isRead==1 then
			emailIcon=CCSprite:createWithSpriteFrameName("letterIconRead.png")
		else
			emailIcon=CCSprite:createWithSpriteFrameName("letterIconNoRead.png")
		end
		emailIcon:setAnchorPoint(ccp(0.5,0.5))
		emailIcon:setPosition(ccp(50,bgHeight/2))
		backSprie:addChild(emailIcon,2)

		local timeStr=G_getDataTimeStr(time)
		local timeLabel=GetTTFLabel(timeStr,G_t11)
		timeLabel:setAnchorPoint(ccp(0,0.5))
		timeLabel:setPosition(emailIcon:getPositionX()+emailIcon:getContentSize().width/2+8,emailIcon:getPositionY()+emailIcon:getContentSize().width/3)
		backSprie:addChild(timeLabel,2)
		
		-- 标题
		local challengeStr=""
		if isVictory==0 then
			challengeStr=getlocal("alienWeapon_report_rob_title",{enemyName,getlocal("you")})
		else
			challengeStr=getlocal("alienWeapon_report_trade_title",{enemyName,getlocal("you")})
		end
		local challengeLabel=GetTTFLabelWrap(challengeStr,G_t6,CCSizeMake(bgWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		challengeLabel:setAnchorPoint(ccp(0,0.5))
		cell:addChild(challengeLabel,2)
		challengeLabel:setPosition(emailIcon:getPositionX()+emailIcon:getContentSize().width/2+8,emailIcon:getPositionY()-emailIcon:getContentSize().width/3)

		local function showBattle()
			if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
			if battleScene.isBattleing==true then
				do return end
			end

			local function fightAction()
				if reportVo.report==nil or SizeOfTable(reportVo.report)==0 then
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
				else
					local isAttacker=false
					if reportVo.type==1 then
						isAttacker=true
					end
					local data={data=reportVo,isAttacker=isAttacker,isReport=true}
					data.battleType=7
					battleScene:initData(data)
				end
			end
			-- 需要请求content
			if reportVo.initReport==false then
				local function callback()
					local reportVoTab=alienWeaponTradeReportVoApi:getReportList()
					local reportVo=reportVoTab[idx+1]
					if reportVo==nil then
						do return end
					end
					fightAction()
				end
				alienWeaponTradeReportVoApi:requestReportContent(callback,reportVo.rid)
			else
				fightAction()
			end			
		end
		local resultSp
		local scale=0.3
		if isVictory==1 then
			resultSp=LuaCCSprite:createWithSpriteFrameName("SuccessHeader.png",showBattle)
		else
			resultSp=LuaCCSprite:createWithSpriteFrameName("LoseHeader.png",showBattle)
		end
		resultSp:setScale(scale)
    	resultSp:setPosition(ccp(bgWidth-resultSp:getContentSize().width/2*scale-10,bgHeight/2+5))
    	resultSp:setTouchPriority(-(self.layerNum-1)*20-2)
		resultSp:setIsSallow(true)
    	cell:addChild(resultSp,2)


		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

--点击了cell或cell上某个按钮
function alienWeaponTradeReportDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		if battleScene.isBattleing==true then
			do return end
		end
        PlayEffect(audioCfg.mouseClick)
		local num=alienWeaponTradeReportVoApi:getNum()
		local hasMore=alienWeaponTradeReportVoApi:hasMore()
		local nextHasMore=false
		if hasMore and tostring(idx)==tostring(num) then
			local function getlogCallback()
		    	self.canClick=true
				local newNum=alienWeaponTradeReportVoApi:getNum()
				local diffNum=newNum-num
				local nextHasMore=alienWeaponTradeReportVoApi:hasMore()
				if nextHasMore then
					diffNum=diffNum+1
				end
				local recordPoint = self.tv:getRecordPoint()
				self:refresh()
				recordPoint.y=-(diffNum-1)*self.normalHeight+recordPoint.y
				self.tv:recoverToRecordPoint(recordPoint)
				self.canClick=false
		    end
			if self.canClick==false then
				alienWeaponTradeReportVoApi:setFlag(-1)
				local minrid,maxrid=alienWeaponTradeReportVoApi:getMinAndMaxRid()
				local isPage=nil
			    if minrid>0 or maxrid>0 then
			    	isPage=true
			    end
			    alienWeaponTradeReportVoApi:requestReportList(getlogCallback,isPage,minrid,maxrid)
			end
		else
			if self.mailClick==0 then
				self.mailClick=1
				local reportVoTab=alienWeaponTradeReportVoApi:getReportList()
				local reportVo=reportVoTab[idx+1]
				if reportVo==nil then
					do return end
				end

				if reportVo.initReport==false then
					local function callback()
						local reportVoTab=alienWeaponTradeReportVoApi:getReportList()
						local reportVo=reportVoTab[idx+1]
						if reportVo==nil then
							do return end
						end
						self:checkIsRead(reportVo)
					end
					alienWeaponTradeReportVoApi:requestReportContent(callback,reportVo.rid)
				else
					self:checkIsRead(reportVo)
				end
			end
		end
    end
end

function alienWeaponTradeReportDialog:checkIsRead(reportVo)
	if reportVo.isRead==0 then
		alienWeaponTradeReportVoApi:setIsRead(reportVo.rid)
		if self==nil or self.tv==nil then
			do return end
		end
		local recordPoint = self.tv:getRecordPoint()
		self:refresh()
		self.tv:recoverToRecordPoint(recordPoint)
		self:showDetailDialog(reportVo)
	else
		self:showDetailDialog(reportVo)
	end
end


function alienWeaponTradeReportDialog:showDetailDialog(report)
	if report then
		local layerNum=self.layerNum+1
		local td=alienWeaponTradeReportDetailDialog:new(layerNum,report,nil)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_report_title"),false,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
end

function alienWeaponTradeReportDialog:tick()
	if self.mailClick>0 then
		self.mailClick=0
	end
	local flag=alienWeaponTradeReportVoApi:getFlag()
	if flag==0 then
		self:refresh()
		alienWeaponTradeReportVoApi:setFlag(1)
	end
end

function alienWeaponTradeReportDialog:refresh()
	if self~=nil then
		if self.noEmailLabel then
			if alienWeaponTradeReportVoApi:getNum()==0 then
				self.noEmailLabel:setVisible(true)
			else
				self.noEmailLabel:setVisible(false)
			end
		end
		if self.readAllBtn then
			self.readAllBtn:setEnabled(alienWeaponTradeReportVoApi:getUnreadNum() > 0)
		end
		if self.removeAllBtn then
			self.removeAllBtn:setEnabled(alienWeaponTradeReportVoApi:getTotalNum() > 0)
		end
		if self.tv~=nil then
			self.tv:reloadData()
		end
	end
end

function alienWeaponTradeReportDialog:getDataFromServer()
	local function getlogCallback()
    	self:initTv()
        if alienWeaponTradeReportVoApi:getNum()==0 and self.noEmailLabel then
			self.noEmailLabel:setVisible(true)
		end
    end
    local isPage=nil
    local minrid,maxrid=0,0
    alienWeaponTradeReportVoApi:requestReportList(getlogCallback,isPage,minrid,maxrid)
end

function alienWeaponTradeReportDialog:doUserHandler()

	local function readAllFunc()
		local function callback()
			if self==nil or self.tv==nil then
				do return end
			end
			-- 清空数据
			alienWeaponTradeReportVoApi:clear()
			-- 重新从服务器拉数据
			self:getDataFromServer()
		end
		alienWeaponTradeReportVoApi:readAllReport(callback)
	end

	self.readAllBtn=GetButtonItem("emailAllReadBtn.png","emailAllReadBtn_Down.png","emailAllReadBtn_Down.png",readAllFunc,1301,nil,nil)
	local readAllSpriteMenu=CCMenu:createWithItem(self.readAllBtn)
	readAllSpriteMenu:setPosition(ccp(140,60))
	readAllSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(readAllSpriteMenu,2)
	self.readAllBtn:setEnabled(alienWeaponTradeReportVoApi:getUnreadNum() > 0)


	local function removeFunc()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		local function removeAllCallback(fn,data)
			if base:checkServerData(data)==true then
				alienWeaponTradeReportVoApi:deleteAll()
				alienWeaponTradeReportVoApi:setTotalNum(0)
				alienWeaponTradeReportVoApi:setUnreadNum(0)
				alienWeaponTradeReportVoApi:setFlag(0)
				if self.parentDialog and self.parentDialog.refreshUnReadReport then
					self.parentDialog:refreshUnReadReport()
				end
				base:tick()
				self:close(false)
			end
		end
		socketHelper:alienweapon_dellog(nil,removeAllCallback,2)
	end
	self.removeAllBtn=GetButtonItem("letterBtnDelete.png","letterBtnDelete_Down.png","letterBtnDelete_Down.png",removeFunc,1302)
	local removeAllMenu=CCMenu:createWithItem(self.removeAllBtn)
	removeAllMenu:setPosition(ccp(self.bgLayer:getContentSize().width-140,60))
	removeAllMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	self.bgLayer:addChild(removeAllMenu,2)
	self.removeAllBtn:setEnabled(alienWeaponTradeReportVoApi:getTotalNum() > 0)

end

function alienWeaponTradeReportDialog:dispose()
	self.parentDialog = nil
	self.readAllBtn = nil
	self.removeAllBtn = nil
	self.mailClick=nil
	self.canClick=nil
	self.normalHeight=nil
	self.tv = nil
	self.tvHeight=nil
	self.noEmailLabel=nil
    self.bgLayer=nil
    self.layerNum=nil
end







chatDialogNewTab1={}

function chatDialogNewTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.selectedTabIndex=0
	self.chatDialog=nil
	self.cellBgTab={}
	self.cellBgTab2={}
    self.isFirst=true
    self.chatType=1
    self.waitTransCount=0
    self.waitTipTb = {}--等待服务器确认发出的图标
    self.eventListener=nil--监听事件，刷新tv用
    -- self.selectedSubTabIndex=0
	self.refreshFudai = nil 
    return nc
end

function chatDialogNewTab1:getMsgLuckybg()
	return chatVoApi2:getLuckyBagBg(1)
end

function chatDialogNewTab1:init(layerNum,selectedTabIndex,chatDialog,chatType)
	self.closeStatus=0
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.selectedTabIndex=selectedTabIndex
	self.chatDialog=chatDialog
    if chatType and chatType>3 then
		self.chatType=chatType
	end

	local function eventListener(event,rType)
		print("refreshUI: ", rType,self.chatType)
		if self.chatType == rType and self.tv and self.tv:getIsScrolled()==false then--rType  刷新类型
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
        end
    end
    self.eventListener=eventListener
    eventDispatcher:addEventListener("chatDialog.refreshUI",eventListener)

    local  function refreshFudai(event, data)
		if self.refreshluckybag then
			self:refreshluckybag(1)
		end
	end
	self.refreshFudai = refreshFudai
	eventDispatcher:addEventListener("chatDialog.refreshFudai",refreshFudai)

	-- self:resetTab()
    self:initTableView()
    
    return self.bgLayer
end

--设置对话框里的tableView
function chatDialogNewTab1:initTableView()
    local function callBack(...)
	    return self:eventHandlerNew(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-15,self.bgLayer:getContentSize().height-248),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,88+60))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function chatDialogNewTab1:eventHandlerNew(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local msgNum=chatVoApi:getChatNum(self.chatType)
		if msgNum<=0 then
			do return end
		end
		return msgNum
	elseif fn=="tableCellSizeForIndex" then
		local chatVo=chatVoApi:getChatVo(idx+1,self.chatType)
		if chatVo==nil then
			do return end
		end

		local addH=0
		if self.chatDialog:isShowTopBkg() then
			addH=60
		end

		local msgData=chatVo.msgData
		local height=msgData.height
		if chatVo.contentType ==  3 then
            tmpSize=CCSizeMake(G_VisibleSizeWidth-20,height+10+10+45+addH)
        else
			tmpSize=CCSizeMake(G_VisibleSizeWidth-20,height+10+32+45+addH)--10聊天内容框下面预留的空隙,32时间文字所占高度,45名称最上面预留的空隙
		end
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		return chatVoApi2:eventHandler(idx, self.chatType, self)
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

--点击了cell或cell上某个按钮 type 1:用户信息,2:战报,3:军团战战报，5:远征战报; 100 装备信息; 13叛军(海盗)坐标，可以跳转地图,101将领试炼任务ID
function chatDialogNewTab1:cellClick(idx,type)
	chatVoApi2:cellClick(idx, type, self.chatType, self)
end

function chatDialogNewTab1:tick()
	chatVoApi2:tick(self, self.chatType, true)
end

function chatDialogNewTab1:refreshluckybag()
	if self and self.tv then
		chatVoApi2:refreshluckybag(1)
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

function chatDialogNewTab1:resetTvPos()
	local recordPoint = self.tv:getRecordPoint()
	if recordPoint.y<0 then
		recordPoint.y=0
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

function chatDialogNewTab1:refresh()
	if self and self.tv then
		chatVoApi2:refreshluckybag(1)
		self.tv:reloadData()
		local selectedLanguage=chatVoApi:getSelectedLanguage()
		chatVoApi:setNoNewData(self.chatType,selectedLanguage)
		self:resetTvPos()
		self.isFirst=true
	end
end

function chatDialogNewTab1:refreshJustTv()
	if self and self.tv then
		chatVoApi2:refreshluckybag(1)
		self.tv:reloadData()
		self:resetTvPos()
	end
end

--用户处理特殊需求,没有可以不写此方法
function chatDialogNewTab1:doUserHandler()
	
end

function chatDialogNewTab1:reloadChatDialog1WhenChatLogin()
	if self and self.tv and chatVoApi:getIsReload() then
		chatVoApi2:refreshluckybag(1)
		self.tv:reloadData()
		chatVoApi:setIsReload(false) 
	end
end

function chatDialogNewTab1:dispose()
	eventDispatcher:removeEventListener("chatDialog.refreshUI",self.eventListener)	
	self.eventListener = nil
	self.closeStatus=nil
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.selectedTabIndex=nil
	--self.chatDialog=nil
	self.cellBgTab=nil
	self.cellBgTab2=nil
	self.waitTransCount=0
	self.chatType=1
	self.waitTipTb = nil
	self.refreshFudai=nil
	chatVoApi2:refreshluckybag(1)
	-- self.selectedSubTabIndex=nil
    self=nil
end







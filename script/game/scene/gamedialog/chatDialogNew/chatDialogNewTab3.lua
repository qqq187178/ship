chatDialogNewTab3={}

function chatDialogNewTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.tableCell1={}
    self.layerNum=nil
	self.selectedTabIndex=0
	self.chatDialog=nil
	self.cellBgTab={}
	self.cellBgTab2={}
    self.isFirst=true
    self.waitTransCount=0
    self.waitTipTb = {}
    self.eventListener = nil
	self.refreshFudai = nil
    return nc
end

function chatDialogNewTab3:getMsgLuckybg()
	return chatVoApi2:getLuckyBagBg(2)
end

function chatDialogNewTab3:init(layerNum,selectedTabIndex,chatDialog)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.selectedTabIndex=selectedTabIndex
	self.chatDialog=chatDialog

	local function eventListener(event,rType)
		print("refreshUI: ", rType,self.selectedTabIndex + 1)
		if rType == self.selectedTabIndex + 1 and self.tv and self.tv:getIsScrolled()==false then--rType  刷新类型
			chatVoApi2:refreshluckybag(2)
			local recordPoint = self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)
        end
    end
    self.eventListener=eventListener
    eventDispatcher:addEventListener("chatDialog.refreshUI",eventListener)

	local  function refreshFudai(event, data)
		if self.refreshluckybag then
			self:refreshluckybag(2)
		end
	end
	self.refreshFudai = refreshFudai
	eventDispatcher:addEventListener("chatDialog.refreshFudai",refreshFudai)

    self:initTableView()
    
    return self.bgLayer
end

--设置对话框里的tableView
function chatDialogNewTab3:initTableView()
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
function chatDialogNewTab3:eventHandlerNew(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local msgNum=chatVoApi:getChatNum(self.selectedTabIndex+1)
		if msgNum<=0 then
			do return end
		end
		return msgNum
	elseif fn=="tableCellSizeForIndex" then
		local chatVo=chatVoApi:getChatVo(idx+1,self.selectedTabIndex+1)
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
		return chatVoApi2:eventHandler(idx, self.selectedTabIndex+1, self)
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

--点击了cell或cell上某个按钮 type 1:用户信息,2:战报; 100 装备信息
function chatDialogNewTab3:cellClick(idx,type)
   chatVoApi2:cellClick(idx, type, self.selectedTabIndex+1, self)
end

function chatDialogNewTab3:tick()
	chatVoApi2:tick(self, self.selectedTabIndex+1)
end

function chatDialogNewTab3:resetTvPos()
	local recordPoint = self.tv:getRecordPoint()
	if recordPoint.y<0 then
		recordPoint.y=0
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

--用户处理特殊需求,没有可以不写此方法
function chatDialogNewTab3:doUserHandler()
	
end

function chatDialogNewTab3:reloadChatDialog3WhenChatLogin()
	if self and self.tv then
		chatVoApi2:refreshluckybag(2)
		self.tv:reloadData()
	end
end

function chatDialogNewTab3:refreshJustTv()
	if self and self.tv then
		chatVoApi2:refreshluckybag(2)
		self.tv:reloadData()
		self:resetTvPos()
	end
end

function chatDialogNewTab3:refreshluckybag()
	if self and self.tv then
		chatVoApi2:refreshluckybag(2)
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

function chatDialogNewTab3:dispose()	
	eventDispatcher:removeEventListener("chatDialog.refreshUI",self.eventListener)	
	self.eventListener = nil
    self.tv=nil
    self.bgLayer=nil
    self.tableCell1=nil
    self.layerNum=nil
	self.selectedTabIndex=nil
	--self.chatDialog=nil
	waitTransCount=0
	self.cellBgTab=nil
	self.cellBgTab2=nil
	chatVoApi2:refreshluckybag(2)
    self=nil
end







-- 关卡的Tab
storyTechTab={}

function storyTechTab:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.parent=nil
	self.bgLayer=nil
	self.tv=nil
	self.layerNum=nil

	return nc
end


function storyTechTab:init(layerNum,parent,size)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.bgLayer:setContentSize(size)

	self:initTableView()
	
	return self.bgLayer
end


--设置对话框里的tableView
function storyTechTab:initTableView()
	local function callBack(...)
		return self:eventHandler(...)
	end
	local tvHight = G_VisibleSizeHeight-360
	local tvPosY = 90+(G_VisibleSizeHeight-350-tvHight)
	if self.monthCardOpen then
		tvHight = tvHight - 60
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,tvHight),nil)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0.5,1))
	self.tv:setPosition(ccp(10,tvPosY))
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(110)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function storyTechTab:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then

		return 0
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,120)
		return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function storyTechTab:dispose()
	self.parent=nil
	self.bgLayer=nil
	self.tv=nil
	self.layerNum=nil
	self=nil
end

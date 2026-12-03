acOpenyearTab3 ={}
function acOpenyearTab3:new(layerNum)
        local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    return nc
end

function acOpenyearTab3:init()
	self.bgLayer=CCLayer:create()

	local banner = G_addSp_noPlist(self.bgLayer, "public/acKndj/ac_kndj_banner_s.png", ccp(0,G_SH - 255), {anchorCcp=ccp(0,0)})

    local fs = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fs=22
    end
	local lbH=self.bgLayer:getContentSize().height-200
	local desLb=GetTTFLabelWrap(getlocal("activity_openyear_des3"),fs,CCSize(460,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    desLb:setAnchorPoint(ccp(0,0.5))
    desLb:setPosition(50,lbH)
	desLb:setColor(ccc3(255,235,156))
    self.bgLayer:addChild(desLb)

    self.tvH= G_SH - 260
    self:addTV()

	return self.bgLayer
end

function acOpenyearTab3:addTV()
	self.cellHeight=156
	self.taskTb=acOpenyearVoApi:getCurrentTaskState()
	self.cellNum=SizeOfTable(self.taskTb)

	local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)
    -- self.tv:setMaxDisToBottomOrTop(120)

    --以下代码处理上下遮挡层
   local function forbidClick()
   
   end
   self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
   self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
   self.topforbidSp:setAnchorPoint(ccp(0,0))
   local topY
   local topHeight
   if(self.tv~=nil)then
     local tvX,tvY=self.tv:getPosition()
     topY=tvY+self.tv:getViewSize().height
     topHeight=G_SH-topY
   else
     topHeight=0
     topY=0
   end
   self.topforbidSp:setContentSize(CCSize(G_SW,topHeight))
   self.topforbidSp:setPosition(0,topY)
   self.bgLayer:addChild(self.topforbidSp)

   self.topforbidSp:setContentSize(CCSize(G_SW,115))
   self.topforbidSp:setVisible(false)
end

function acOpenyearTab3:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then	 	
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize=CCSizeMake(G_SW,self.cellHeight)
		return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local cellNode
        local bH = 154
        local cellData = self.taskTb[idx+1].value
        if cellData then
            local backSprie =G_addSp(cell, ccp(9,0), "ac_kndj_task_f.png", {anchorCcp=ccp(0,0)})
    
            local taskName = G_addWrapLb(backSprie,ccp(10,bH - 20),"",G_getLS(20,16),G_SW - 20)

            local taskNum = G_addWrapLb(backSprie,ccp(G_SW - 30,bH - 30),"",G_getLS(20,16),G_SW -20,{anchorCcp=ccp(1,0.5),lbType = "right"})
			taskNum:setVisible(false)
            local function goBtnCallback1(idx,y)
                    self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,idx + 1,"",22,7)
            goBtn:setAnchorPoint(ccp(0.5,0.5))
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            bigRewardMenu:setPosition(ccp(G_SW - goBtn:getContentSize().width / 2 - 40,bH / 2))
            backSprie:addChild(bigRewardMenu)
    
            local rd = FormatItem(cellData.reward, nil, true)
            local itemW1 = 70
            local midW1 = 10
            local sx = 58
            for k,v in pairs(rd) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),bH / 2 - 15))
                backSprie:addChild(icon)
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setTag(88)
                numLb:setPosition(icon:getContentSize().width-5,5)
                icon:addChild(numLb)
        
                if v.type == "p" then
                    G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
                end
            end
            cellNode = {goBtn = goBtn,taskNum = taskNum,btnLable = btnLable,taskName = taskName}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

function acOpenyearTab3:updateCell(cell,idx)
	local valueTb = self.taskTb[idx].value
	local typeStr=valueTb.key
	local titleStr=getlocal("activity_chunjiepansheng_" .. typeStr .. "_title",{self.taskTb[idx].haveNum,valueTb.needNum})
    cell.taskName:setString(titleStr)
    
    local index = self.taskTb[idx].index
    if index>10000 then    -- 已完成(已领取)
        G_changeBtnNormalImage(cell.goBtn,"newUI_btn5.png")
        cell.goBtn:setEnabled(false)
        cell.btnLable:setString(getlocal("activity_jinjiezhuangbei_2"))
	elseif index>1000 then  --未完成
        cell.goBtn:setEnabled(true)
		G_changeBtnNormalImage(cell.goBtn,"newUI_btn5.png")
        cell.btnLable:setString(getlocal("ac_zjzb_lb8"))
    else
        cell.goBtn:setEnabled(true)
        cell.btnLable:setString(getlocal("superEquipLimit_tab1_drawBtn"))
		G_changeBtnNormalImage(cell.goBtn,"newUI_btn6.png")
    end
end 

function acOpenyearTab3:goBtnBack(idx)
	local valueTb = self.taskTb[idx].value
    local index = self.taskTb[idx].index
    if index>1000 then  -- 未完成
		G_goToDialog(valueTb.key,4,true)
	elseif index>10000 then  -- 已完成(已领取)
		
    else
		local action="taskreward"
		local function refreshFunc(rewardlist)
			self.taskTb=acOpenyearVoApi:getCurrentTaskState()
			local recordPoint=self.tv:getRecordPoint()
			self.tv:reloadData()
			self.tv:recoverToRecordPoint(recordPoint)

			-- 此处加弹板
			if rewardlist then
				local data = {
                    dataTb = rewardlist,
                    layerNum = self.layerNum
                }
                acOpenyearVoApi:showOyRewardDialog(data)
			end
		end
		acOpenyearVoApi:socketOpenyear(action,refreshFunc,valueTb.index)
    end
end

function acOpenyearTab3:refresh()
	if self.tv then
		self.taskTb=acOpenyearVoApi:getCurrentTaskState()
		local recordPoint=self.tv:getRecordPoint()
		self.tv:reloadData()
		self.tv:recoverToRecordPoint(recordPoint)
	end
end

function acOpenyearTab3:tick()
end

function acOpenyearTab3:dispose( )
    self.layerNum=nil
end
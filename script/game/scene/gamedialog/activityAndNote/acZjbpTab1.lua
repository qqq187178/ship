acZjbpTab1=commonDialog:new()

function acZjbpTab1:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acZjbpTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.vo = acZjbpVoApi:getAcVo()
    self:initTableView()
    return self.bgLayer
end

function acZjbpTab1:initTableView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,400))
    self.taskLayer:setPosition(0,G_SH - 965)
    self.bgLayer:addChild(self.taskLayer)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(G_SW,G_VisibleSizeHeight-555)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg
    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(maskLb)
    self:setMask()

    local tvY = 400
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvY),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(1)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)
end

function acZjbpTab1:tick()
    self:setMask()
end

function acZjbpTab1:setMask()
    if acZjbpVoApi:acIsStop()==true then
        self.touchDialogBg:setVisible(true)
        self.touchDialogBg:setPosition(ccp(0,0))
    else
        self.touchDialogBg:setVisible(false)
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
end

function acZjbpTab1:eventHandler(handler,fn,idx,cel)
    local taskList = self.vo.acCfg.taskList
    local width = G_SW - 20
    local height = 133
    local bg_height = 130
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(taskList)==nil)then
            return 0
        end
        return #taskList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        local cellData = taskList[idx + 1]
        if cellData then
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_zjbp_task_sc9.png",CCRect(14, 14, 1, 1),cellClick)
            backSprie:setContentSize(CCSizeMake(G_SW - 20, bg_height))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setTag(1000+idx)
            backSprie:setPositionX(10)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie)
    
            local text_floor =G_addSp(backSprie, ccp(3,bg_height-20), "ac_zjbp_task_tf.png", {anchorCcp=ccp(0,0.5)})
    
            local taksName = G_addWrapLb(text_floor,ccp(10,17),"",G_getLS(20,16),G_SW - 20)

            local scoreIcon = G_addSp(backSprie, ccp(G_getW(taksName) + 15, height - 22), "commonPropIcon_zjbp_p1.png", {anchorCcp=ccp(0, 0.5), childNum=2,scale = 0.4})
            local valueLb = G_addLb(backSprie, ccp(G_getPx(scoreIcon) +(G_getW(scoreIcon) * 0.5), height - 20), FormatNumber(cellData.point), G_getLS(20,18), {anchorCcp=ccp(0, 0.5), childNum=2})
          
            local function goBtnCallback1(idx,y)
                    self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,idx + 1,"前往",22,7)
            goBtn:setAnchorPoint(ccp(0.5,0.5))
            goBtn:setDisabledImage(nil)
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            bigRewardMenu:setPosition(ccp(width - goBtn:getContentSize().width / 2 - 20,height / 2 - 10))
            backSprie:addChild(bigRewardMenu)

            local taksNum =GetTTFLabel("",G_getLS(20,18))
            taksNum:setAnchorPoint(ccp(0.5,0.5))
            taksNum:setPosition(ccp(bigRewardMenu:getPositionX(),bigRewardMenu:getPositionY() + G_getH(goBtn) / 2 + 10))
            backSprie:addChild(taksNum)
    
            local rd = FormatItem(cellData.r, nil, true)
            local itemW1 = 70
            local midW1 = 10
            local sx = 45
            for k,v in pairs(rd) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-10)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),13))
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
            cellNode = {goBtn = goBtn,taksNum = taksNum,btnLable = btnLable,taksName = taksName,valueLb = valueLb,scoreIcon = scoreIcon}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acZjbpTab1:updateCell(cell,idx)
    local cellData = self.vo.task[idx]
    local cellCfg = self.vo.acCfg.taskList[idx]
    -- cell.valueLb:setString(cellCfg.point)
    local num =  math.floor(cellData[1] / cellCfg.value )
    cell.taksNum:setString(getlocal("activity_newyearseve_prompt1_1",{num}))
    cell.taksName:setString(getlocal("ac_zjbp_task_" ..cellCfg.type,{[1] = cellData[1],[2] = cellCfg.value}))

    -- cell.scoreIcon:setPosition(G_getW(cell.taksName) + 5,115)
    -- local size = cell.scoreIcon:boundingBox().size
    -- cell.valueLb:setPosition(G_getPx(cell.scoreIcon) + size.width,115)
    cell.valueLb:setVisible(false)
    cell.scoreIcon:setVisible(false)
    local state = acZjbpVoApi:checkTaskState(idx)
    if state == 1 then  
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn5.png")
        cell.goBtn:setNormalImage(spNormal)
        cell.btnLable:setString(getlocal("ac_zjzb_lb8"))
        cell.taksNum:setVisible(false)
    elseif state == 2 then 
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
        cell.btnLable:setString(getlocal("superEquipLimit_tab1_drawBtn"))
        cell.goBtn:setNormalImage(spNormal)
        cell.taksNum:setVisible(true)
    end
end 

function acZjbpTab1:goBtnBack(idx)
    local state = acZjbpVoApi:checkTaskState(idx)
    if state == 1 then  
        local cfg = self.vo.acCfg.taskList[idx]
        G_goToDialog(cfg.type, self.layerNum,true)
    elseif state == 2 then 
        local function callback(data)
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                self.tv:reloadData()
                FormatItem2(data, true, true)
                local cellData = self.vo.task[idx]
                local cellCfg = self.vo.acCfg.taskList[idx]
                local num = math.floor(cellData[1] / cellCfg.value )
                G_dadian2("ac_zjbp_task_".. cellCfg.type,num)
            end
        end
        acZjbpVoApi:getTaskRewardData(idx,callback)
    end
end

function acZjbpTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

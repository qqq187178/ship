acJsctTab1={}

function acJsctTab1:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}
	return nc
end	

function acJsctTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acJsctTab1:initView()
    self.vo= acJsctVoApi:getAcVo()
    self.banner = G_addSp_noPlist(self.bgLayer, "public/acJsct/ac_Jsct_banner.png", ccp(0,G_SH-75-356), {anchorCcp=ccp(0,0)})
    self:initProItem()

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(G_SW,G_VisibleSizeHeight-432)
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

    local MH = 1136 
    local taskf1 =G_addSp(self.bgLayer, ccp(G_SW / 2,G_SH - (MH - 677.2)), "ac_Jsct_task_title2.png", {anchorCcp=ccp(0.5,0.5)})
    local tasktxt1 = G_addWrapLb(taskf1,ccp(G_getW(taskf1) / 2,G_getH(taskf1) / 2),getlocal("lldj_task_cj_btn"),G_getLS(18,16),600,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
    
    local taskf2 =G_addSp(self.bgLayer, ccp(G_SW / 2,G_SH - (MH - 496.8)), "ac_Jsct_task_title1.png", {anchorCcp=ccp(0.5,0.5)})
    local tasktxt2 = G_addWrapLb(taskf2,ccp(G_getW(taskf2) / 2,G_getH(taskf2) / 2),getlocal("activity_nationalDay_tab3"),G_getLS(18,16),600,{anchorCcp=ccp(0.5,0.5),lbType = "center"})

    local tips = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,G_SH - (MH - 469.5)),getlocal("ac_jsct_task2_tips"),G_getLS(20,16),G_SW,{anchorCcp=ccp(0.5, 0.5),lbType="center",fColor = ccc3(244,135,57)})
    
    self:createTsTaskNode()
end

function acJsctTab1:createTsTaskNode()
    local tsTaskData = acJsctVoApi:getTsTaskData()
    if self.tsTaskNode then
        self.tsTaskNode:removeFromParentAndCleanup(true)
    end
    local WH = 138
    self.tsTaskNode = G_addNode(self.bgLayer,ccp(G_SW / 2,G_SH - (1136 - 588.3)),{size = CCSizeMake(622,WH),anchorCcp = ccp(0.5,0.5)})
       
    local backSprie =G_addSp(self.tsTaskNode, ccp(0,0), "ac_Jsct_task_floor2.png", {anchorCcp=ccp(0,0)})
    backSprie:setTouchPriority(-(self.layerNum-1)*20-9)
    local taskName = G_addWrapLb(backSprie,ccp(10,WH - 12),"",G_getLS(20,16),G_SW - 20)

    local taskNum = G_addWrapLb(backSprie,ccp(G_SW - 30,WH - 30),"",G_getLS(20,16),G_SW -20,{anchorCcp=ccp(1,0.5),lbType = "right"})
    
    local function goBtnCallback1(idx,y)
        local state = acJsctVoApi:checkTaskState(tsTaskData.index)
        if state == 1 then  
            G_goToDialog(tsTaskData.type, self.layerNum,true)
        elseif state == 2 then 
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jsct then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acJsctVoApi:updateData(sData.data.jsct)
                        FormatItem2(sData.data.jsct.reward, true, true)
                        G_dadian2("ac_jsct_task_" .. tsTaskData.index,1)
                        self:updateUI()
                        self:createTsTaskNode()
                        self.parent:refreshRedPoint()
                    end
                end
            end
            socketHelper:jsct_taskreward(tsTaskData.index,callback)
        end
    end
    local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,111,"",22,7)
    goBtn:setAnchorPoint(ccp(0.5,0.5))
    goBtn:setSelectedImage(nil)
    local bigRewardMenu=CCMenu:createWithItem(goBtn)
    bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-10)
    bigRewardMenu:setPosition(ccp(G_SW - goBtn:getContentSize().width / 2 - 30,WH / 2 - 15))
    backSprie:addChild(bigRewardMenu)

    local rd = FormatItem(tsTaskData.r, nil, true)
    local itemW1 = 80
    local midW1 = 10
    local sx = 65
    for k,v in pairs(rd) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,nil)
        icon:setTouchPriority(-(self.layerNum-1)*20-10)
        icon:setAnchorPoint(ccp(0.5,0))
        icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),12))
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
    local cellNode = {goBtn = goBtn,taskNum = taskNum,btnLable = btnLable,taskName = taskName}
    self:updateCell(cellNode,nil,tsTaskData)
end

function acJsctTab1:setMask()
    if acJsctVoApi:acIsStop()==true then
        self.touchDialogBg:setVisible(true)
        self.touchDialogBg:setPosition(ccp(0,0))
    else
        self.touchDialogBg:setVisible(false)
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
end

function acJsctTab1:tick()
    self:setMask()
end

function acJsctTab1:updateUI()
    for key, value in pairs(self.proItem) do
        local num = acJsctVoApi:getJsctProNum(key) + self.vo.rl[key]
        value.proNum:setString(num)
    end
end

function acJsctTab1:initProItem()
    local proCfg = {
        {npos = ccp(91.6,40),ipos = ccp(67.5,127)},
        {npos = ccp(256.5,40),ipos = ccp(67.5,127)},
        {npos = ccp(418,40),ipos = ccp(67.5,127)},
    }
    local rdList = FormatItem(self.vo.acCfg.activeProp)
    local iWidth = 130
    for i = 1,#proCfg do
        local cfg= proCfg[i]
        local rd = rdList[i]
        local rnode = G_addNode(self.banner,cfg.npos,{size = CCSizeMake(iWidth,184),anchorCcp = ccp(0,0)})
        local item = G_addItem(rnode,self.layerNum+1,cfg.ipos,100,rd,{isHideInfoPanelNum = true,isNoBg = true,anchorCcp = ccp(0.5,0.5),tag = i})
        local proName = G_addWrapLb(rnode,ccp(cfg.ipos.x,cfg.ipos.y - 53),rd.name,G_getLS(18,16),iWidth,{anchorCcp=ccp(0.5,0.5),lbType = "center",fColor = ccc3(243,209,92)})
        local proTips = G_addWrapLb(rnode,ccp(cfg.ipos.x,G_getPy(proName) - 22),getlocal("ac_cwdfs_lab10"),G_getLS(18,16),iWidth,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
        local proNum = G_addWrapLb(rnode,ccp(cfg.ipos.x,G_getPy(proTips) - 25),"",G_getLS(18,16),iWidth,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
        self.proItem[i] = {proNum = proNum,item = item,rnode = rnode}
    end
end

function acJsctTab1:initTableView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.taskData = acJsctVoApi:getSortData()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 680),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)
end


function acJsctTab1:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local height = 145
    local size = CCSizeMake(width,height - 6)
    if fn=="numberOfCellsInTableView" then
        if(next(self.taskData)==nil)then
            return 0
        end
        return #self.taskData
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
        local cellData = self.taskData[idx + 1]
        if cellData then
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(14, 14, 1, 1),cellClick)
            backSprie:setContentSize(CCSizeMake(620, height - 10))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setTag(1000+idx)
            backSprie:setPositionX(12)
            -- backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie)
    
            local text_floor =G_addSp(backSprie, ccp(0,height - 41), "newUI_bkg8.png", {anchorCcp=ccp(0,0)})
    
            local taskName = G_addWrapLb(text_floor,ccp(10,17),"",G_getLS(20,16),G_SW - 20)

            local taskNum = G_addWrapLb(backSprie,ccp(G_SW - 30,height - 30),"",G_getLS(20,16),G_SW -20,{anchorCcp=ccp(1,0.5),lbType = "right"})
          
            local function goBtnCallback1(idx,y)
                    self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,idx + 1,"",22,7)
            goBtn:setAnchorPoint(ccp(0.5,0.5))
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            bigRewardMenu:setPosition(ccp(width - goBtn:getContentSize().width / 2 - 30,height / 2 - 15))
            backSprie:addChild(bigRewardMenu)
    
            local rd = FormatItem(cellData.r, nil, true)
            local itemW1 = 80
            local midW1 = 10
            local sx = 65
            for k,v in pairs(rd) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-8)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),12))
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
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acJsctTab1:updateCell(cell,idx,cfg)
    local cellCfg
    if idx then
        cellCfg = self.taskData[idx]
    else
        cellCfg = cfg
    end
    local cellData = self.vo.task[cellCfg.index]
    local params = {}
    if cellCfg.type == "xf" then
        local cur = cellData[1]
        params = {[1] = FormatNumber(cur),[2] = FormatNumber(cellCfg.value)}
    else
        local cur = cellData[1] > cellCfg.value and cellCfg.value or cellData[1]
        params = {[1] = FormatNumber(cur),[2] = FormatNumber(cellCfg.value)}
    end
    local title = G_getTaskName(cellCfg.type,params)
    cell.taskName:setString(title)
    cell.taskNum:setString(getlocal("ac_jsct_task_pro",{cellCfg.limit - cellData[2],cellCfg.limit}))
    local state = acJsctVoApi:checkTaskState(cellCfg.index)
    if state == 1 then  
        cell.goBtn:setEnabled(true)
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn5.png")
        cell.goBtn:setNormalImage(spNormal)
        cell.btnLable:setString(getlocal("ac_zjzb_lb8"))
    elseif state == 2 then 
        cell.goBtn:setEnabled(true)
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn6.png")
        cell.btnLable:setString(getlocal("superEquipLimit_tab1_drawBtn"))
        cell.goBtn:setNormalImage(spNormal)
    elseif state == 3 then 
        local spNormal = CCSprite:createWithSpriteFrameName("newUI_btn5.png")
        cell.goBtn:setNormalImage(spNormal)
        cell.goBtn:setEnabled(false)
        cell.btnLable:setString(getlocal("activity_jinjiezhuangbei_2"))
    end
end 

function acJsctTab1:goBtnBack(idx)
    local cfg = self.taskData[idx]
    local state = acJsctVoApi:checkTaskState(cfg.index)
    if state == 1 then  
        G_goToDialog(cfg.type, self.layerNum,true)
    elseif state == 2 then 
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jsct then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acJsctVoApi:updateData(sData.data.jsct)
                    FormatItem2(sData.data.jsct.reward, true, true)
                    G_dadian2("ac_jsct_task_" .. cfg.index,1)
                    self.taskData = acJsctVoApi:getSortData()
                    self.tv:reloadData()
                    self:updateUI()
                    self.parent:refreshRedPoint()
                end
            end
        end
        socketHelper:jsct_taskreward(cfg.index,callback)
    end
end

function acJsctTab1:dispose()
    self.proItem = {}
    G_rj("public/acJsct/ac_Jsct_banner.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

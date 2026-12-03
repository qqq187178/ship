acLjmxDialog=commonDialog:new()

function acLjmxDialog:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    G_ap("public/acLjmx/acLjmx")
    G_ap("public/acZjbp/acZjbp")
    nc.bigRArr = {}
	return nc
end	

function acLjmxDialog:initBg()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.vo= acLjmxVoApi:getAcVo()

    local banner = G_addSp_noPlist(self.bgLayer, "public/acLjmx/ac_ljmx_banner.jpg", ccp(0,G_SH-75 - 318), {anchorCcp=ccp(0,0)})

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(1,0.5))
    timeLabel:setPosition(ccp(G_SW - 25,G_SH - 96))
    self.bgLayer:addChild(timeLabel)
    timeLabel:setColor(ccc3(0,0,0))
    self.timeLabel = timeLabel
    G_addWrapLb(self.bgLayer,ccp(G_SW - 10,G_SH - 108),getlocal("ac_ljmx_tips"),G_getLS(18,16),390,{lbTypeV = "top",fColor = ccc3(0,0,0),lbType = "right",anchorCcp = ccp(1,1)})

    self.taskProLb = G_addWrapLb(self.bgLayer,ccp(20,G_SH - 410),"",G_getLS(20,16),G_SW - 20)
    self:initBigReward()
    -- local tb = {anchorCcp = ccp(1, 0.5)}
    -- G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 40, G_SH-180), 4, "ac_ljmx_info_des",tb)
end

function acLjmxDialog:loadingData()
    local function ljmxRefreshCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ljmx then
            acLjmxVoApi:updateData(sData.data.ljmx)
            self:updateUI()
            self:initTableView()
        end
    end
    socketHelper:ljmx_refresh(ljmxRefreshCallBack)
end

function acLjmxDialog:updateUI()
    local cur,max = acLjmxVoApi:getCurAndMaxPro()
    self.taskProLb:setString(getlocal("ac_ljmx_taks_pro",{cur,max}))

    -- 1未到时间 2可领取 3已领取 4已到时间未完成
    local arr = {1,2,3,4,1,2}
    for key, value in pairs(self.bigRArr) do
        value.lockSp:setVisible(false)
        value.mask:setVisible(false)
        value.doneSp:setVisible(false)
        value.doneEff:setVisible(false)
        local state = acLjmxVoApi:checkBigRewardState(key)
        if state == 1 then
            value.lockSp:setVisible(true)
            value.mask:setVisible(true)
            local floor = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ljmx_sd.png")
            value.rfloor:setDisplayFrame(floor)
        elseif state == 2 then
            value.doneEff:setVisible(true)
            local floor = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ljmx_yx.png")
            value.rfloor:setDisplayFrame(floor)
        elseif state == 3 then
            value.doneSp:setVisible(true)
            local floor = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ljmx_yx.png")
            value.rfloor:setDisplayFrame(floor)
        elseif state == 4 then
            -- value.mask:setVisible(true)
            local floor = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_ljmx_sz.png")
            value.rfloor:setDisplayFrame(floor)
        end
    end
end

function acLjmxDialog:initBigReward()
    local sx = 60
    local mid = 24
    local width = 80
    local y = G_SH - 345
    local cPos = width * 0.5
    local bigRData = acLjmxVoApi:getBigRData()

    local function callFun(idx)
        local state = acLjmxVoApi:checkBigRewardState(idx)
        if state == 2 then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ljmx then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acLjmxVoApi:updateData(sData.data.ljmx)
                        FormatItem2(sData.data.ljmx.reward, true, true)
                        self:updateUI()
                    end
                end
            end
            socketHelper:ljmx_bigreward(idx,callback)
            return false
        end
        return true
    end

    for i = 1,#bigRData do
        local rd = bigRData[i]
        local x = (i - 1) * (width + mid) + sx
        local rnode = G_addNode(self.bgLayer,ccp(x,y),{size = CCSizeMake(width,width)})
        local rfloor = G_addSp(rnode,ccp(cPos,cPos),"ac_ljmx_sd.png",{noTouch = true,anchorCcp = ccp(0.5,0.5)})
        local doneEff = G_addOneEff(rnode,ccp(cPos,cPos),9,"ac_ljmx_eff_done",{scale = 1.4,delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,anchorCcp=ccp(0.5,0.5)})
        local item = G_addItem(rnode,self.layerNum+1,ccp(cPos,cPos),70,rd,{isNoBg = true,anchorCcp = ccp(0.5,0.5),callFun = callFun,tag = i})
        local mask = G_addSp(rnode,ccp(cPos,cPos),"ac_ljmx_sd.png",{noTouch = true,anchorCcp = ccp(0.5,0.5),opacity = 120})
        local doneSp = G_addSp(rnode,ccp(cPos,-8),"ac_ljmx_dh.png",{noTouch = true,anchorCcp = ccp(0.5,0)})
        local lockSp = G_addSp(rnode,ccp(cPos,0),"ac_ljmx_lock.png",{noTouch = true,anchorCcp = ccp(0.5,0)})
        doneEff:setVisible(false)
        self.bigRArr[i] = {doneEff = doneEff,mask = mask,item = item,rnode = rnode,doneSp = doneSp,rfloor = rfloor,lockSp = lockSp}
    end
end

function acLjmxDialog:initTableView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.taskData = acLjmxVoApi:getSortData()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 421),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,0))
    self.taskLayer:addChild(self.tv)
end


function acLjmxDialog:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local height = 170
    local size = CCSizeMake(width,height)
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
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_zjbp_task_sc9.png",CCRect(14, 14, 1, 1),cellClick)
            backSprie:setContentSize(CCSizeMake(620, 165))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setTag(1000+idx)
            backSprie:setPositionX(12)
            -- backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie)
    
            local text_floor =G_addSp(backSprie, ccp(3,165-20), "newUI_taskTitleBg.png", {anchorCcp=ccp(0,0.5)})
    
            local taksName = G_addWrapLb(text_floor,ccp(10,17),"",G_getLS(20,16),G_SW - 20)
          
            local function goBtnCallback1(idx,y)
                    self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,idx + 1,"",22,7)
            goBtn:setAnchorPoint(ccp(0.5,0.5))
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            bigRewardMenu:setPosition(ccp(width - goBtn:getContentSize().width / 2 - 30,height / 2 - 10))
            backSprie:addChild(bigRewardMenu)

            local taksNum =GetTTFLabel("",G_getLS(20,18))
            taksNum:setAnchorPoint(ccp(0.5,0.5))
            taksNum:setPosition(ccp(bigRewardMenu:getPositionX(),bigRewardMenu:getPositionY() + G_getH(goBtn) / 2 + 10))
            backSprie:addChild(taksNum)
    
            local rd = FormatItem(cellData.r, nil, true)
            local itemW1 = 85
            local midW1 = 10
            local sx = 55
            for k,v in pairs(rd) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-10)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),22))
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
            cellNode = {goBtn = goBtn,taksNum = taksNum,btnLable = btnLable,taksName = taksName}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acLjmxDialog:updateCell(cell,idx)
    local cellCfg = self.taskData[idx]
    local cellData = self.vo.task[self.vo.cd][cellCfg.index]
    local params = {}
    if cellCfg.type ~= "dl2" then
        local cur = cellData[1] > cellCfg.value and cellCfg.value or cellData[1]
        params = {[1] = FormatNumber(cur),[2] = FormatNumber(cellCfg.value)}
    end
    local title = G_getTaskName(cellCfg.type,params)
    cell.taksName:setString(title)
    local state = acLjmxVoApi:checkTaskState(cellCfg.index)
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

function acLjmxDialog:goBtnBack(idx)
    local cfg = self.taskData[idx]
    local state = acLjmxVoApi:checkTaskState(cfg.index)
    if state == 1 then  
        G_goToDialog(cfg.type, self.layerNum,true)
    elseif state == 2 then 
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.ljmx then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acLjmxVoApi:updateData(sData.data.ljmx)
                    FormatItem2(sData.data.ljmx.reward, true, true)
                    self.taskData = acLjmxVoApi:getSortData()
                    self.tv:reloadData()
                    self:updateUI()
                end
            end
        end
        socketHelper:ljmx_reward(self.vo.cd,cfg.index,callback)
    end
end

function acLjmxDialog:dispose()
    G_rp("public/acZjbp/acZjbp")
    G_rp("public/acLjmx/acLjmx")
    G_rj("public/acLjmx/ac_ljmx_banner.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

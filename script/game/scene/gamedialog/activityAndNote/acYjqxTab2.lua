acYjqxTab2={}

function acYjqxTab2:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}
    nc.boxNodeArr = {}
	return nc
end	

function acYjqxTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acYjqxTab2:initView()

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_SH - 205)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,115)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)


    self.vo= acYjqxVoApi:getAcVo()
    local bannerPic = "ac_yjqx_boxf.png"
    if self.vo and self.vo.appear and self.vo.appear >= 6 then
        bannerPic = "ac_yjqx_boxf_v"..self.vo.appear..".png"
    elseif self.vo and self.vo.appear and self.vo.appear >= 3 then
        bannerPic = "ac_yjqx_boxf_v3.png"
    end
    self.banner = G_addSp(self.bgLayer, ccp(0,0), bannerPic, {childNum = 1,anchorCcp=ccp(0,0)})

    local dH = 56
    local size = SizeOfTable(self.vo.acCfg.reward2)
    self.maxPro = self.vo.acCfg.reward2[size].need
    local proSpr = AddProgramTimer(self.banner,ccp(386,dH),101,102,nil,"ac_yjqx_pro_f.png","ac_yjqx_pro.png",103)
    self.timerSprite = tolua.cast(self.banner:getChildByTag(101),"CCProgressTimer")
    self.timerSprite:setPercentage(self.vo.pn / self.maxPro * 100)
    local pW,pH = G_getW(proSpr),G_getH(proSpr)
    for key, value in pairs(self.vo.acCfg.reward2) do
         --宝箱
        local function jumpFunc(idx)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
        end
        local rd = FormatItem(value.r,nil,true)[1]
        local x = pW * (key / size)
       
        local btn_tjlb,btn_tjlbMenu = G_addBtn(proSpr, self.layerNum+1, ccp(x,pH / 2), "", "ac_jszlg_box.png", "ac_jszlg_box.png", jumpFunc, {tag = value.index,anchorCcp=ccp(0.5, 0.5),childNum = 10})
        btn_tjlb:setDisabledImage(nil)
        btn_tjlb:setSelectedImage(nil)

        local rLb = G_addLb(proSpr,ccp(x,-32),value.need,G_getLS(18,16),{anchorCcp = ccp(0.5,0.5)})

        local function boxTouch(tag, obj)
            local ln = 4
            local size = SizeOfTable(FormatItem(value.r,nil,true)) 
            local th = math.ceil(size / ln) * 230  + 60
            local ptb = {
                showProNum = true,
            }
            if self.vo.r2[tag] <= 0 then
                ptb.okBtnStr = getlocal("superEquipLimit_tab1_drawBtn")
                ptb.okFunc = function ()
                    self:clickBox(tag)
                end
                th = th + 40
            end
            G_showReward5(self.layerNum+2, CCSizeMake(540, th), nil,value.r,getlocal("ac_jjhd_award"), ln ,ptb)
            return false
        end

        local rItem,temp= G_addItem(proSpr,self.layerNum+1,ccp(x,pH / 2),80,rd,{callFun = boxTouch,touchNum = 4,isNoBg = true,childNum = 10,anchorCcp = ccp(0.5,0.5),tag = value.index})
        rItem:setOpacity(0)
      
        --可领特效
        local boxCanEffSp = G_addOneEff(proSpr, ccp(x,pH / 2), 9, "ac_jszlg_canRewardEff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0, tag=100})
        -- 晃一晃
        local time = 0.11
        local rotate1 = CCRotateTo:create(time, 15)
        local rotate2 = CCRotateTo:create(time, -15)
        local rotate3 = CCRotateTo:create(time, 10)
        local rotate4 = CCRotateTo:create(time, -10)
        local rotate5 = CCRotateTo:create(time, 0)
        local delay = CCDelayTime:create(1)
        local acArr = CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(delay)
        local seq = CCSequence:create(acArr)
        local repeatForever = CCRepeatForever:create(seq)
        boxCanEffSp:runAction(repeatForever)
        boxCanEffSp:setVisible(false)
        self.boxNodeArr[value.index] = {rItem = rItem,btn_tjlb =btn_tjlb,boxCanEffSp = boxCanEffSp,need = value.need}
    end

    local keyStr = "ac_yjqx_tab2_pro_num"
    if self.vo and self.vo.appear and self.vo.appear >= 3 then
        keyStr = "ac_yjqx_tab2_pro_num_v"..self.vo.appear
    end
    self.hbLb = G_addWrapLb(self.banner,ccp(50,dH),getlocal(keyStr,{FormatNumber(self.vo.pn)}),G_getLS(18,16),110,{anchorCcp=ccp(0,0.5),lbType = "left",lbTypeV = "top"})
end

function acYjqxTab2:updateUI()
    local max = 0 
    local size = SizeOfTable(self.vo.acCfg.reward2)
  
    local keyStr = "ac_yjqx_tab2_pro_num"
    if self.vo and self.vo.appear and self.vo.appear >= 3 then
        keyStr = "ac_yjqx_tab2_pro_num_v"..self.vo.appear
    end
    self.hbLb:setString(getlocal(keyStr,{self.vo.pn}))

    for key, value in pairs(self.boxNodeArr) do
        -- value.btn_tjlb:setVisible(self.vo.pn < value.need)
        value.boxCanEffSp:setVisible(self.vo.pn >= value.need and self.vo.r2[key] == 0)
        local able = value.boxCanEffSp:isVisible()
        if able then
            -- value.rItem:setScale(0)
            value.btn_tjlb:setOpacity(0)
        else
            -- value.rItem:setScale(1)
            value.btn_tjlb:setOpacity(255)
        end
       
        if self.vo.r2[key] > 0 then
            value.btn_tjlb:setVisible(true)
            local spNormal = CCSprite:createWithSpriteFrameName("ac_jszlg_boxOpen.png")
            value.btn_tjlb:setNormalImage(spNormal)
        end

        if self.vo.pn >= value.need then
            if max < key then
                max = key
            end
        end
    end
    self.timerSprite:setPercentage(max / size * 100)
end

function acYjqxTab2:clickBox(idx)
    local cfg = self.vo.acCfg.reward2[idx]
    if self.vo.pn >= cfg.need and self.vo.ch ~= 0 then
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.yjqx then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acYjqxVoApi:updateData(sData.data.yjqx)
                    FormatItem2(sData.data.yjqx.reward, true, true)
                    local function effEnd()
                        self:updateUI()
                        self.parent:refreshRedPoint()
                    end
                    G_dadian2("ac_yjqx_exchange_2_" .. idx)
                    local btn_tjlb = self.boxNodeArr[idx].btn_tjlb
                    G_addOneEff(btn_tjlb, getCenterPoint(btn_tjlb), 9, "ac_jszlg_openBoxEff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0, isOne=true, callBack=effEnd})
                end
            end
        end
        socketHelper:yjqx_exchange(2,idx,callback)
    else
        local str = getlocal("ac_yjqx_box_tips")
        G_showTipsDialog(str)
    end
end

function acYjqxTab2:initTableView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.taskData = acYjqxVoApi:getSortData()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH - 310),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(0,100))
    self.taskLayer:addChild(self.tv)
end

function acYjqxTab2:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local height = 151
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
        local bH = 149
        local cellData = self.taskData[idx + 1]
        if cellData then
            local backSprie =G_addSp(cell, ccp(9,0), "ac_yjqx_task_f.png", {anchorCcp=ccp(0,0)})
    
            local taskName = G_addWrapLb(backSprie,ccp(10,bH - 20),"",G_getLS(20,16),G_SW - 20)

            local taskNum = G_addWrapLb(backSprie,ccp(G_SW - 30,bH - 30),"",G_getLS(20,16),G_SW -20,{anchorCcp=ccp(1,0.5),lbType = "right"})
          
            local function goBtnCallback1(idx,y)
                    self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",goBtnCallback1,idx + 1,"",22,7)
            goBtn:setAnchorPoint(ccp(0.5,0.5))
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            bigRewardMenu:setPosition(ccp(width - goBtn:getContentSize().width / 2 - 30,bH / 2 - 15))
            backSprie:addChild(bigRewardMenu)
    
            local rd = FormatItem(cellData.r, nil, true)
            local itemW1 = 70
            local midW1 = 10
            local sx = 58
            for k,v in pairs(rd) do
                local icon,iconScale
                icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,nil)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),35))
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

            local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(14,14,1,1),function()end)
            local rect=CCSizeMake(622,30)
            touchDialogBg:setContentSize(rect)
            touchDialogBg:setOpacity(200)
            touchDialogBg:setAnchorPoint(ccp(0,0))
            touchDialogBg:setPosition(ccp(0,0))
            backSprie:addChild(touchDialogBg,20)
            local tips = G_addWrapLb(touchDialogBg,ccp(622 / 2,15),"",G_getLS(20,16),622,{anchorCcp=ccp(0.5, 0.5),lbType="center",fColor = ccc3(244,135,57)})

            cellNode = {goBtn = goBtn,taskNum = taskNum,btnLable = btnLable,taskName = taskName,tips = tips}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acYjqxTab2:updateCell(cell,idx,cfg)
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
    local tipsStr = getlocal("ac_yjqx_task_tips1")
    if cellCfg.isReset == 2 then
        tipsStr = getlocal("ac_yjqx_task_tips2")
    end
    cell.tips:setString(tipsStr)

    local title = G_getTaskName(cellCfg.type,params)
    cell.taskName:setString(title)
    cell.taskNum:setString(getlocal("ac_jsct_task_pro",{cellCfg.limit - cellData[2],cellCfg.limit}))
    local state = acYjqxVoApi:checkTaskState(cellCfg.index)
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

function acYjqxTab2:goBtnBack(idx)
    local cfg = self.taskData[idx]
    local state = acYjqxVoApi:checkTaskState(cfg.index)
    if state == 1 then  
        G_goToDialog(cfg.type, self.layerNum,true)
    elseif state == 2 then 
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.yjqx then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acYjqxVoApi:updateData(sData.data.yjqx)
                    FormatItem2(sData.data.yjqx.reward, true, true)
                    G_dadian2("ac_yjqx_task_" .. cfg.index,1)
                    self.taskData = acYjqxVoApi:getSortData()
                    self.tv:reloadData()
                    self:updateUI()
                    self.parent:refreshRedPoint()
                end
            end
        end
        socketHelper:yjqx_taskreward(cfg.index,callback)
    end
end

function acYjqxTab2:dispose()
    self.proItem = {}
    self.boxNodeArr = {}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

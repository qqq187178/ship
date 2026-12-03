hcgcTaskPanel = smallDialog:new()
function hcgcTaskPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 580
    nc.thisH = 620

    return nc
end


function hcgcTaskPanel:dispose()
    
    if self.callBack then
        self.callBack()
    end
    self.thisW = nil
    self.thisH = nil
end

function hcgcTaskPanel:init(layerNum, callBack, unlockEffFun)
    
    self.layerNum = layerNum
    self.callBack=callBack
    self.unlockEffFun=unlockEffFun

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("hcgc_main_btn_lb1"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()

    if G_getCache("hcgc_task_guid2")=="true" then
        hcgcGuide:toNextStep(2, 2, "hcgc_task_guid2")
    elseif G_getCache("hcgc_task_guid4")=="true" then
        hcgcGuide:toNextStep(4, 2, "hcgc_task_guid4")
    elseif G_getCache("hcgc_task_guid8")=="true" then
        hcgcGuide:toNextStep(8, 2, "hcgc_task_guid8")
    end
end

--设置对话框里的tableView
function hcgcTaskPanel:initTableView()
local over1=hcgcVoApi:task1_isOver()
    local over2=hcgcVoApi:task2_isOver()
    self.isTab1=over1==false
    self.tabBtn1=nil
    self.tabBtn2=nil

    local function tabClkFun(a, b, tag)
        self.isTab1=tag==0
        if tag==0 then
            self.tabBtn1:initWithSpriteFrameName("hcgc_tabBtn1.png")
            self.tabBtn2:initWithSpriteFrameName("hcgc_tabBtn2.png")
        else
            self.tabBtn1:initWithSpriteFrameName("hcgc_tabBtn2.png")
            self.tabBtn2:initWithSpriteFrameName("hcgc_tabBtn1.png")
        end

        self.tv:reloadData()

        if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkClkTaskTab2 then
            newGuidMgr:checkClkTaskTab2()
        end

        if G_getCache("hcgc_task_guid2")=="true" then
            if state1==true or state2==true then
                hcgcGuide:toNextStep(2,3, "hcgc_task_guid2")
            else
                hcgcGuide:toNextStep(2,4, "hcgc_task_guid2")
            end
        elseif G_getCache("hcgc_task_guid8")=="true" then
            local recordPoint=self.tv:getRecordPoint()
            recordPoint.y=-1*self.taskTvY or 0
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    if over1==false or over2==false then
        self.tvH=self.thisH-55
        local isTwoTab=over1==false and over2==false

        if isTwoTab==true then
            self.tvH=self.thisH-120
            local btnW=262
            self.tabBtn1=G_addSp(self.bgLayer, ccp(self.thisW*0.5-btnW*0.5, self.thisH-80), "hcgc_tabBtn1.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=6, callFun=tabClkFun, tag=0})
            G_addLb(self.tabBtn1, G_getC(self.tabBtn1), getlocal("hcgc_task_tab1"), 20, {anchorCcp=ccp(0.5,0.5)})
            self.tabBtn2=G_addSp(self.bgLayer, ccp(self.thisW*0.5+btnW*0.5, self.thisH-80), "hcgc_tabBtn2.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=6, callFun=tabClkFun, tag=1})
            G_addLb(self.tabBtn2, G_getC(self.tabBtn1), getlocal("hcgc_task_tab2"), 20, {anchorCcp=ccp(0.5,0.5)})


            local state1,state2=hcgcVoApi:taskHasDraw()
            if state1 then
                self.leftIcon=G_addSp(self.tabBtn1, ccp(G_getW(self.tabBtn1), G_getH(self.tabBtn1)), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,1)})
            end

            if state2 then
                self.rightIcon=G_addSp(self.tabBtn2, ccp(G_getW(self.tabBtn2), G_getH(self.tabBtn2)), "hcgc_newTipsSp.png", {anchorCcp=ccp(1,1)})
            end
        end

        self.tabLen=0
        for k,v in pairs(mergeFactoryCfg.taskList2) do
            self.tabLen=self.tabLen+1
        end

         local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, self.tvH),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
        self.tv:setPosition(ccp(0,15))
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(60)
    end

    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.gotoTaskTab2 and newGuidMgr:gotoTaskTab2()  then
        tabClkFun(nil,nil,1)
    end
end

function hcgcTaskPanel:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        if self.isTab1 then
            return CCSizeMake(self.thisW, self.tvH)
        else
            return CCSizeMake(self.thisW,self.tabLen*140)
        end
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.isTab1 then
            self:initTab1(cell)
        else
            self:initTab2(cell)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccScrollEnable"  then
        if self.isTab1 then
            return 0
        else
            return 1
        end
    end
end

function hcgcTaskPanel:initTab1(cell)
    -- {index=12,type=3,troop="a10031",need={merge={{p204=1,index=1}}},r={merge={{p301=1,index=1}}}},
    local tix=hcgcVoApi:getCurTask1Idx()
    local cfg=mergeFactoryCfg.taskList1[tix]
    local cellH=self.tvH

    local iconBkg=G_addSp(cell, ccp(self.thisW*0.5, cellH), "hggc_smallBkg.png", {anchorCcp=ccp(0.5,1)})

    local needTb=FormatItem(cfg.need, true, true)
    local function infofun(tag)
        hcgcVoApi:showCellInfoPanel(self.layerNum, needTb[tag].key)
    end

    local itemW1=120
    local midW1=50
    local len1=#needTb
    local isComplete=true
    local sx=G_getCenterSx(G_getW(iconBkg), itemW1, len1, midW1)
    for k,v in pairs(needTb) do
        local curNum=hcgcVoApi:findCellNum(v.key)
        local icon
        if curNum<v.num then
            isComplete=false
            local showNumStr=curNum.."/"..v.num
            icon=G_addItem(iconBkg, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1), G_getH(iconBkg)*0.5+20), itemW1, v, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true, showNumStr=showNumStr})
        else
            icon=G_addItem(iconBkg, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1), G_getH(iconBkg)*0.5+20), itemW1, v, {anchorCcp=ccp(0.5,0.5), touchNum=5})
            G_addSp(icon, ccp(G_getW(icon)*0.5, G_getH(icon)*0.5), "hcgc_ok.png", {anchorCcp=ccp(0.5,0.5)})
        end
        icon:setScale(itemW1/G_getW(icon))
        G_addBtn(iconBkg, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1)+80, G_getH(iconBkg)*0.5+80), "", "new_info_btn.png","new_info_btn_down.png", infofun, {anchorCcp=ccp(0.5,0.5), tag=k})
    end

    local sy=cellH-G_getH(iconBkg)+30
    local backSprie=G_addScale9Sp(cell, ccp(5,sy), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-10,160), {anchorCcp=ccp(0,1)} )
    local mBkg2=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("award"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    -- G_addLb(cell, ccp(self.thisW*0.5, sy), getlocal("award"), 20, {anchorCcp=ccp(0.5,1)})
    
    local getTb=FormatItem(cfg.r, true, true)
    local itemW1=100
    local midW1=50
    local len1=#getTb
    local sx=G_getCenterSx(G_getW(backSprie), itemW1, len1, midW1)
    for k,v in pairs(getTb) do
        G_addItem(backSprie, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1), 20), itemW1, v, {anchorCcp=ccp(0.5,0), touchNum=5, isShowNum=true})
    end

    local homeLevel=buildingVoApi:getBuildiingVoByBId(1).level
    if cfg.type==1 and cfg.building==12 and homeLevel<13 then
        local function gotoFun()
            self:close()
            G_goToDialog("centerBuild",3,true)
        end
        local tipStr = getlocal("hcgc_qs_need_build_lv", {homeLevel, 13})
        G_addLb(cell, ccp(self.thisW*0.5, 110), tipStr, G_getLS(20,16), {anchorCcp=ccp(0.5,1), fColor=G_ColorRed})

        G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5, 20), getlocal("resourceWar_lb13"), "newUI_btn1.png", "newUI_btn1.png", gotoFun, {anchorCcp=ccp(0.5, 0)})
    else

        local function gotoFun()
            -- type=目标类型（1=解锁建筑，2=解锁关卡，3=解锁战舰生产，4=清扫基地
            if cfg.type==2 then
                self:close()
                G_closeAllCommonDialog()
                if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfOpenChapter then
                    -- newGuidMgr:checkIfOpenChapter()
                elseif hcgcVoApi:getCurTask1Idx()==2 then
                else
                    G_goToDialog("cn",self.layerNum,true)
                end
            elseif cfg.type==1 or cfg.type==3 then
                -- G_goto(GT_tankfactory, self.layerNum+1, 2)

                self:close()
                G_closeAllCommonDialog()
                local mapScale = 1
                if portScene and portScene.sceneSp then
                    mapScale = portScene.sceneSp:getScale()
                end
                if cfg.type==1 and cfg.index>1 then
                    portScene:focus(G_SW*0.5-736*mapScale, G_SH*0.5-(2048-1113)*mapScale)
                else
                    portScene:focus(G_SW*0.5-950*mapScale, G_SH*0.5-(2048-1003)*mapScale)
                end

                if G_getCache("hcgc_task_guid4")=="true" then
                    hcgcGuide:toNextStep(4,3, "hcgc_task_guid4")
                end
            elseif cfg.type==4 then
                -- G_goToDialog("pe",self.layerNum,true)
                self:close()
                G_closeAllCommonDialog()
                local mapScale = 1
                if portScene and portScene.sceneSp then
                    mapScale = portScene.sceneSp:getScale()
                end
                local curIdx=hcgcVoApi:getCurTask1Idx()
                local tCfg=mergeFactoryCfg.taskList1[curIdx]
                portScene:focus(G_SW*0.5-tCfg.location[1]*mapScale, G_SW*0.5-tCfg.location[2]*mapScale)
            end
        end
        
        G_addBtn(cell, self.layerNum, ccp(self.thisW*0.5, 20), getlocal("resourceWar_lb13"), "newUI_btn1.png", "newUI_btn1.png", gotoFun, {anchorCcp=ccp(0.5, 0)})

        G_addLb(cell, ccp(self.thisW*0.5, 110), hcgcVoApi:getTaskName(cfg), 22, {anchorCcp=ccp(0.5,1)})
    end
end

function hcgcTaskPanel:initTab2(cell)
    local infoTb=hcgcVoApi:getTask2()
    local taskTb=mergeFactoryCfg.taskList2
    local cfgTb={}

    local ixs=0
    for m,n in pairs(infoTb) do
        ixs=ixs+1
        local taskType=m
        local cfg=taskTb[m][n[1]]

        local curNum = n[2]
        local maxNum = cfg.num[1]
        local index=cfg.group or ixs
        if curNum<maxNum then
            index=-10000+index
        elseif n[3]==0 then
            index=-100000+index
        end

        table.insert(cfgTb, {taskType, cfg, n, index})
    end

    local function sortFun(a,b)
        if a[4]<b[4] then
            return true
        end
    end
    table.sort(cfgTb, sortFun)

    
    local bkgH=140
    local cellH=self.tabLen*bkgH
    for k,v in pairs(cfgTb) do
        local cellWidth = self.thisW-10
        local cellHeight = bkgH
        local fontSize = G_getLS(20,16)
        local cfg = v[2]
        local curNum = v[3][2]
        local maxNum = cfg.num[1]
        local sy=cellH-bkgH*k

        if G_getCache("hcgc_task_guid8")=="true" and v[1]=="jq12" then
            local showStr="hcgcGuide_lb__8__1"
            if curNum<maxNum then
                showStr="hcgcGuide_lb__8__2"
            end
            if self.guidLabel then
                self.guidLabel:setString(getlocal(showStr))
            else
                self.guidLabel=hcgcGuide:toNextStep(8, 3, "hcgc_task_guid8", showStr)
                self.taskTvY=sy
            end
        end

        local cellBg=G_addScale9Sp(cell, ccp(10,sy), "hggc_descBkg.png", CCRect(14,14,1,1), CCSizeMake(cellWidth-8,cellHeight-5), {anchorCcp=ccp(0,0)} )
        
        local posX,posY = 10,(cellHeight-4)*0.5
        if curNum<maxNum then--未完成
            local function goFun(tag,object)
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    G_closeAllCommonDialog()

                    if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkLevelUpBuild then
                        self:close()
                        newGuidMgr:checkLevelUpBuild()
                        do return end
                    end
                    
                    local index=1
                    if v[1]=="jq20" then
                        index=1
                    elseif v[1]=="jq21" then
                        index=2
                    elseif v[1]=="jq3" then
                        index=3
                    elseif v[1]=="jq25" then
                        index=4
                    elseif v[1]=="jq10" then
                        index=5
                    elseif v[1]=="jq12" then
                        index=6
                        if G_getCache("hcgc_task_guid8")=="true" then
                            hcgcGuide:stopGuide()
                            G_setCache("hcgc_task_guid8","false")
                        end
                    end
                    local obj={type=v[1], num=cfg.num, num2=cfg.num2, index=index}
                    chapterTaskVoApi:setCurIdx(16)
                    chapterTaskVoApi:gotoModelByType(obj, self.layerNum)
                    self:close()


                    if G_getCache("hcgc_task_guid2")=="true" then

                        G_setCache("hcgc_task_guid2", "false")
                        hcgcGuide:toNextStep(2,0,"hcgc_task_guid2")
                    end
                end
            end
            local goItem=GetButtonItem("newUI_btn2.png","newUI_btn2.png","newUI_btn2.png",goFun,taskIndex,getlocal("activity_heartOfIron_goto"),fontSize)
            goItem:setAnchorPoint(ccp(1,0))
            local goMenu=CCMenu:createWithItem(goItem)
            goMenu:setPosition(cellWidth-20,10)
            goMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            cellBg:addChild(goMenu)
        elseif v[3][3] == 0 then--未领奖
            local function getCallBack( ... )
                
            end
            local function getFun(tag,object)
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    local function onRequestEnd(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData.data.mergefactory~=nil then
                                hcgcVoApi:refreshData(sData.data.mergefactory)
                                FormatItem2(cfg.r, true, true)

                                if cfg.unlockCells and self.unlockEffFun then
                                    self:close()
                                    self.unlockEffFun(nil,cfg.unlockCells)
                                    do return end
                                end

                                if self.tv then
                                    local recordPoint=self.tv:getRecordPoint()
                                    self.tv:reloadData()
                                    self.tv:recoverToRecordPoint(recordPoint)
                                end

                                local state1,state2=hcgcVoApi:taskHasDraw()
                                if self.rightIcon and state1==false and state2==false then
                                    self.rightIcon:setVisible(false)
                                end

                                if G_getCache("hcgc_task_guid2")=="true" then
                                    if state1==true or state2==true then
                                        hcgcGuide:toNextStep(2,3, "hcgc_task_guid2")
                                    else
                                        hcgcGuide:toNextStep(2,4, "hcgc_task_guid2")
                                    end
                                end

                            end
                        end
                    end
                    socketHelper:mergefactory_task2(v[1], onRequestEnd)
                end
            end
            local getItem=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",getFun,taskIndex,getlocal("daily_scene_get"),fontSize)
            getItem:setAnchorPoint(ccp(1,0))
            local getMenu=CCMenu:createWithItem(getItem)
            getMenu:setPosition(cellWidth-20,10)
            getMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            cellBg:addChild(getMenu)
        elseif v[3][3] == 1 then--已领奖
            G_addLb(cellBg, ccp(cellWidth-100, posY), getlocal("activity_hadReward"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ownedColor})
        end

        local parmTb=v[2].num
        if v[1]=="jq3" then
            parmTb=G_getChapterNum(v[2].num[1])
        end
        local taskStr = getlocal("chapterTask_"..v[1], parmTb)
        local taskLb = GetTTFLabel(taskStr,fontSize)
        taskLb:setAnchorPoint(ccp(0,0.5))
        taskLb:setPosition(posX,bkgH-25)
        cellBg:addChild(taskLb,6)

        local showReward = FormatItem(cfg.r,nil,true)
        local iconSize = 80
        -- 检查tableview是否滑动
        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        for k,v in pairs(showReward) do
            local icon=G_getItemIcon(v,iconSize,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setPosition(ccp(posX,10))
            icon:setAnchorPoint(ccp(0,0))
            cellBg:addChild(icon)

            if v.type~="mergeUnlock" then
                local numLb = GetTTFLabel("x"..FormatNumber(v.num),25)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(G_getW(icon)-2, 2))
                icon:addChild(numLb)
            end

            posX = posX + iconSize*0.8 + 20
        end
    end


end




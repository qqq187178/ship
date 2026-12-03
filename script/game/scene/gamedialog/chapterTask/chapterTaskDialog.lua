chapterTaskDialog=commonDialog:new()

function chapterTaskDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("boatImage/newUI2/newUI_build")
    G_ap("boatImage/newUI2/newUI_chapterTask", 1)
    G_ap("boatImage/newUI2/newUI_chapterTask_img")
    nc.taskCfg={}
    nc.curIdx=1
    return nc
end

function chapterTaskDialog:dispose()
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("boatImage/newUI2/newUI_chapterTask")
    G_rp("boatImage/newUI2/newUI_chapterTask_img")

end

function chapterTaskDialog:setChapterSp()
    local pos=ccp(322,294-141)
    local posTb={ccp(211,294-148), ccp(430,294-168)}
    -- 1=单船，2=组合2船，3=指定图片，4=船+指定图片
    local tcfg=chaptertasksCfg.chapterList[self.curIdx]
    local type=tcfg.picShowType
    local picParam=tcfg.picParam
    local pic1,pic2
    if type==1 then
        pic1=tankCfg[tonumber(RemoveFirstChar(picParam[1]))].iconBig
    elseif type==2 then
        pic1=tankCfg[tonumber(RemoveFirstChar(picParam[1]))].iconBig
        pic2=tankCfg[tonumber(RemoveFirstChar(picParam[2]))].iconBig
    elseif type==3 then
        pic1="chapterTask_pic"..picParam[1]..".png"
        if picParam[1]==1 then
            pos=ccp(337,294-151)
        elseif picParam[1]==9 then
            pos=ccp(338,294-154)
        elseif picParam[1]==6 then
            pos=ccp(342,294-168)
        elseif picParam[1]==8 then
            pos=ccp(349,294-165)
        end
    elseif type==4 then
        pic1=tankCfg[tonumber(RemoveFirstChar(picParam[1]))].iconBig
        pic2="chapterTask_pic"..picParam[2]..".png"
    end

    self.chapterSp1:initWithSpriteFrameName(pic1)

    if pic2 then
        self.chapterSp2:initWithSpriteFrameName(pic2)
        self.chapterSp1:setPosition(posTb[1])
        self.chapterSp2:setPosition(posTb[2])
    else
        self.chapterSp1:setPosition(pos)
        self.chapterSp2:setPosition(ccp(0,9999))
    end

    if self.pic8 then
        self.pic8:stopAllActions()
        self.pic8:removeFromParentAndCleanup(true)
        self.pic8 = nil
    end
    if self.curIdx==8 then
        self.pic8 = CCSprite:createWithSpriteFrameName("world_island_6_125.png")
        self.pic8:setOpacity(0)
        G_addMainBuildAnimateForSkin12(self.pic8,self.pic8:getContentSize().width*0.5,self.pic8:getContentSize().height*0.5)
        self.chapterSp1:getParent():addChild(self.pic8)
        self.pic8:setScale(0.6)
        self.pic8:setPosition(ccp(200,60))

        self.chapterSp1:setVisible(false)
        self.chapterSp2:setVisible(false)
    else
        self.chapterSp1:setVisible(true)
        self.chapterSp2:setVisible(true)
    end
end

function chapterTaskDialog:gotoCell(idx)
    if self.listTv then
        local oneW=self.listTvW+2
        local moveX=(1-idx)*oneW+G_SW*0.5-oneW*0.5
        local maxX=(1-chapterTaskVoApi:getChapterNum())*oneW+G_SW*0.5-oneW*0.5
        moveX=math.max(moveX, maxX)
        moveX=math.min(0, moveX)
        local curPos=self.listTv:getRecordPoint()

        self.listTv:recoverToRecordPoint(ccp(moveX, curPos.y))
    end
end

function chapterTaskDialog:initTableView()
    self.count = 0
    local function closeFunc()
        self:close()

        -- 关闭页面之后如果没打开过签到界面的话就把签到界面弹出来
        local openFlag = newGiftsVoApi:getFirstOpenFlag()
        local newGiftsState=newGiftsVoApi:hasReward()
        if (openFlag == "" or openFlag == nil or tonumber(openFlag) == 0) and (newGiftsState~=-1) then
            newGiftsVoApi:showSignMainDialog(3)
        end
    end
    G_addScale9Sp(self.bgLayer, ccp(G_SW,G_SH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(90, 80), {layerNum=self.layerNum, anchorCcp=ccp(1, 1), touchNum=5, opacity=0, callFun=closeFunc})

    local state = chapterTaskVoApi:getGuideState()
    if state == true then
        chapterTaskVoApi:stopCurStep()
    end
    local function test0()
        -- local allBuildings = buildingVoApi:getAllBuildings()

        -- USE_PRINT_R = 1
        -- print_r(allBuildings,"ablds")
        self:close()
        chapterTaskVoApi:setCurIdx("specialTask")
        chapterTaskGuide:toNextStep({index=1,havePanel=true},113,curStep,curIdx)

        -- chapterTaskVoApi:showSynopsisDialog(4,waitTime,2)
    end
    local function test1()
        self:close()
        chapterTaskVoApi:setCurIdx("specialTask")
        chapterTaskGuide:toNextStep({index=2,havePanel=true},"bag",curStep,curIdx)
        -- chapterTaskVoApi:showSynopsisDialog(4,waitTime,5)
    end
    local function test2()
        self:close()
        chapterTaskVoApi:setCurIdx("specialTask")
        chapterTaskGuide:toNextStep({index=3,havePanel=true},1,curStep,curIdx)
        -- chapterTaskVoApi:showSynopsisDialog(4,waitTime,8)
    end
    -- G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2,G_SH-130), "C2", "BigBtnBlue.png", "BigBtnBlue.png", test0, {anchorCcp=ccp(0.5,1), touchNum=2,childNum=50})
    -- G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2,G_SH-210), "C5", "BigBtnBlue.png", "BigBtnBlue.png", test1, {anchorCcp=ccp(0.5,1), touchNum=2,childNum=50})
    -- G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2,G_SH-290), "C8", "BigBtnBlue.png", "BigBtnBlue.png", test2, {anchorCcp=ccp(0.5,1), touchNum=2,childNum=50})
    if self.panelLineBg then
        self.panelLineBg:removeAllChildrenWithCleanup(true)
        self.panelLineBg=nil
    end

    local bkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "guide3_chapter_bkg.jpg", {anchorCcp=ccp(0.5,1), childNum=1})

    G_addOneEff(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), 12, "chapterTask_eff", {delay = 0.08, childNum=1, scale=2})

    self.curIdx = chapterTaskVoApi:getChapterIndex()
    local str=getlocal("task_tab3_fb_lab4",{self.curIdx}).." "..getlocal("chapterTask_chapterName_"..self.curIdx)
    self.chapterNameLb=G_addLb(self.bgLayer, ccp(20, G_SH-120), str, G_getLS(30,20), {anchorCcp=ccp(0,0.5)})

    self.taskCfg=chapterTaskVoApi:getChapterTaskCfg_sort(self.curIdx)

    self.chapterSp1=G_addSp(bkg, ccp(0,9999), "blueBg.png", {childNum=1, anchorCcp=ccp(0.5,0.5)})
    self.chapterSp2=G_addSp(bkg, ccp(0,9999), "blueBg.png", {childNum=1, anchorCcp=ccp(0.5,0.5)})
    self:setChapterSp()
    
    local function getAllRewardBack( gameOver,waitTime )
        self:close()
        chapterTaskVoApi:showSynopsisDialog(4,waitTime,gameOver)
    end

    local function drawFun()
        chapterTaskVoApi:getTaskReward(nil,getAllRewardBack)
    end
    local function clkBoxFun()
        local canDraw=chapterTaskVoApi:checkIfTaskFinishedAll()
        local btnStr=getlocal("confirm")
        local callFun=nil
        if canDraw and self.curIdx==chapterTaskVoApi:getChapterIndex() then
            btnStr=getlocal("daily_scene_get")
            callFun=drawFun
        end
        local rdTb=chaptertasksCfg.chapterList[self.curIdx].r
        local effTb=chaptertasksCfg.chapterList[self.curIdx].e
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), btnStr, callFun, {}, {rdTb}, getlocal("ac_jjhd_award"),effTb)

        -- local btnTb = {}
        -- btnTb.handler = callFun
        -- btnTb.name = btnStr
        -- G_showRewardSmallDialog2(self.layerNum+1, FormatItem(rdTb), {btnTb}, getlocal("ac_jjhd_award"), nil, getlocal("ac_jjhd_award"), 420, {})
    end

    local sx=G_SW-68
    local sy=G_SH-80-G_getH(bkg)+20+37+15
    self.boxBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(sx,sy), "", "newUI_chapterTask_box.png", "newUI_chapterTask_box.png", clkBoxFun, {anchorCcp=ccp(0.5,0.5), touchNum=2})
    self.lbBkg=G_addScale9Sp(self.bgLayer, ccp(sx,sy-20), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(102, 30), {anchorCcp=ccp(0.5,0.5), childNum=1} )
    G_addWrapLb(self.lbBkg, ccp(G_getW(self.lbBkg)*0.5, G_getH(self.lbBkg)*0.5), getlocal("chapterTask_reward"), G_getLS(22,16), 120, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local canDraw=chapterTaskVoApi:checkIfTaskFinishedAll()
    if canDraw then
        if self.boxEff==nil then
            self.boxEff=G_addOneEff(self.boxBtn, ccp(G_getW(self.boxBtn)*0.5, G_getH(self.boxBtn)*0.5), 12, "chapterTask_eff_box", {delay = 0.08, childNum=1})
        end
        E_addEff1(self.boxBtn)
    end

    local cellBg=G_addScale9Sp(bkg, ccp(0,0), "newUI_chapterTask_bkg1.png", CCRect(57,32,1,1), CCSizeMake(500, 66), {anchorCcp=ccp(0,0)} )
    self.rdLb2=G_addWrapLb(cellBg, ccp(50, 5), getlocal("newUI_speed_lb35"), G_getLS(20,14), 390, {anchorCcp=ccp(0,0), fColor=ccc3(227,139,105)})
    self.rdLb=G_addLb(cellBg, ccp(300, 50), getlocal("chapterTask_rdLb"..self.curIdx), G_getLS(25,18), {anchorCcp=ccp(0.5,0.5), boldFlag=true, fColor=ccc3(255,220,124)})


    self.listTvH=90
    self.listTvW=575*0.3+10
    sy=sy-25-self.listTvH-35
    local function tvCallBack(...)
        return self:listEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_SW-10, self.listTvH),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(5,sy))
    self.bgLayer:addChild(self.listTv,2)

    local titleBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, sy), "newUI_bkg7.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.5), getlocal("newUI_speed_lb34"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    sy=sy-G_getH(titleBkg)-10
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, sy),nil)
    self.bgLayer:setTouchPriority(-41)
    self.tv:setTableViewTouchPriority(-43)
    self.tv:setPosition(ccp(0,5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    self.posTb={}
    local px=G_getPx(self.chapterNameLb)
    local py=G_getPy(self.chapterNameLb)
    table.insert(self.posTb, {px, py})

    local px=G_getPx(self.boxBtn)
    local py=G_getPy(self.boxBtn)
    table.insert(self.posTb, {px, py})

    local px=G_getPx(self.lbBkg)
    local py=G_getPy(self.lbBkg)
    table.insert(self.posTb, {px, py})


    local px=G_getPx(self.rdLb)
    local py=G_getPy(self.rdLb)
    table.insert(self.posTb, {px, py})

    local px=G_getPx(self.rdLb2)
    local py=G_getPy(self.rdLb2)
    table.insert(self.posTb, {px, py})

    self:showEff()
    self:gotoCell(self.curIdx)

    if canDraw == true and self.guideIdx == nil then
        self.guideIdx = 2
    end
    self:showGuide()
end

function chapterTaskDialog:showEff()
    self.chapterNameLb:stopAllActions()
    self.boxBtn:stopAllActions()
    self.lbBkg:stopAllActions()
    self.rdLb:stopAllActions()
    self.rdLb2:stopAllActions()
    
    local px=self.posTb[1][1]
    local py=self.posTb[1][2]
    self.chapterNameLb:setPosition(-300,py)
    E_moveTo(self.chapterNameLb, ccp(px, py), 0.1, nil, 0.1)

    local px=self.posTb[2][1]
    local py=self.posTb[2][2]
    self.boxBtn:setPosition(px+200,py)
    E_moveTo(self.boxBtn, ccp(px, py), 0.2)

    local px=self.posTb[3][1]
    local py=self.posTb[3][2]
    self.lbBkg:setPosition(px+200,py)
    E_moveTo(self.lbBkg, ccp(px, py), 0.2)


    local px=self.posTb[4][1]
    local py=self.posTb[4][2]
    self.rdLb:setPosition(px-10,py-10)
    E_moveTo(self.rdLb, ccp(px, py), 0.2)

    local px=self.posTb[5][1]
    local py=self.posTb[5][2]
    self.rdLb2:setPosition(px-10,py-10)
    E_moveTo(self.rdLb2, ccp(px, py), 0.2)
end

function chapterTaskDialog:listEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return chapterTaskVoApi:getChapterNum()
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.listTvW+2, self.listTvH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function clkFun(a,b,tag)
            if self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                self.curIdx=tag
                self:updateUI()
                self:showEff()
            end
        end
        local pic="guide3_chapterSmall_"..(idx+1)..".jpg"
        local bkg=G_addSp(cell, ccp(self.listTvW*0.5,10), pic, {anchorCcp=ccp(0.5,0), scale=0.3, layerNum=self.layerNum, touchNum=2, callFun=clkFun, tag=idx+1})
        local bw,bh=G_getW(bkg),G_getH(bkg)
        local lbBkg=G_addSp(bkg, ccp(bw,0), "newUI_chapterTask_numBkg.png", {anchorCcp=ccp(1,0), scale=1/0.3})
        G_addLb(lbBkg, ccp(G_getW(lbBkg)*0.66, G_getH(lbBkg)*0.5), (idx+1<10 and "0"..(idx+1) or idx+1), 30, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(243,209,92)})

        if self.curIdx==idx+1 then
            bkg:setPositionY(23)
            G_addSp(cell, ccp(self.listTvW*0.5,10), "newUI_chapterTask_kuang.png", {anchorCcp=ccp(0.5,0)})
        end

        if chapterTaskVoApi:getChapterIndex()<idx+1 then
            G_addScale9Sp(bkg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(bkg), G_getH(bkg)), {anchorCcp=ccp(0,0), childNum=100} )
        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function chapterTaskDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.curIdx>chapterTaskVoApi:getChapterIndex() then
            return 0
        else
            return #self.taskCfg
        end
        -- return #self.taskCfg
    elseif fn=="tableCellSizeForIndex" then           
        return  CCSizeMake(self.bgSize.width - 10,105)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local curIdx=chapterTaskVoApi:getChapterIndex()
        local isCur=self.curIdx==curIdx
        local cellWidth = self.bgSize.width - 10
        local cellHeight = 105
        local fontSize = G_getLS(20,16)
        local taskCfg = self.taskCfg[idx+1]
        local taskIndex = taskCfg.index

        local taskState = isCur and chapterTaskVoApi:getTaskFinishState(taskIndex) or 2
        -- local taskState = 0
        local taskVo = chapterTaskVoApi:getTaskVoByIndex(taskIndex)
        
        local cellBg=G_addScale9Sp(cell, ccp(4,2), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(cellWidth-8,cellHeight-5), {anchorCcp=ccp(0,0)} )
        G_addSp(cellBg, ccp(0,0), "newUI_chapterTask_iconBkg.png", {anchorCcp=ccp(0,0), childNum=1})
        G_addSp(cellBg, ccp(0,0), "chapterTaskIcon_taskIcon"..taskCfg.picType..".png", {anchorCcp=ccp(0,0)})

        if self.guideIdx == nil and taskState ~= 2 then
            self.guideIdx = 1
        end
        
        local posX,posY = cellWidth-70,(cellHeight-4)*0.5
        if taskState == 0 then--未完成
            local function goFun(tag,object)
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local taskCfg = chapterTaskVoApi:getTaskCfgByIndex(tag)
                    -- local taskCfg = chapterTaskVoApi:getTaskCfgByIndex(tag,self.curIdx)
                    if taskCfg then
                        local function initDataFun(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                                
                                chapterTaskVoApi:setCurIdx(self.curIdx)
                                chapterTaskVoApi:gotoModelByType(taskCfg)
                                self:close()
                            end
                        end
                        if chapterTaskVoApi:needSendClk(taskCfg.index)==true then
                            socketHelper:chaptertasks_click(taskCfg.index, initDataFun)
                        else
                            chapterTaskVoApi:setCurIdx(self.curIdx)
                            chapterTaskVoApi:gotoModelByType(taskCfg)
                            self:close()
                        end
                    end
                end
            end
            local goItem=GetButtonItem("newUI_btn2.png","newUI_btn2.png","newUI_btn2.png",goFun,taskIndex,getlocal("activity_heartOfIron_goto"),fontSize)
            goItem:setAnchorPoint(ccp(1,0))
            local goMenu=CCMenu:createWithItem(goItem)
            goMenu:setPosition(cellWidth-20,10)
            goMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            cellBg:addChild(goMenu)
        elseif taskState == 1 then--未领奖
            local function getCallBack( ... )
                self:updateUI()
            end
            local function getFun(tag,object)
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    chapterTaskVoApi:getTaskReward(tag,getCallBack)
                end
            end
            local getItem=GetButtonItem("newUI_btn3.png","newUI_btn3.png","newUI_btn3.png",getFun,taskIndex,getlocal("daily_scene_get"),fontSize)
            getItem:setAnchorPoint(ccp(1,0))
            local getMenu=CCMenu:createWithItem(getItem)
            getMenu:setPosition(cellWidth-20,10)
            getMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            cellBg:addChild(getMenu)
        elseif taskState == 2 then--已领奖
            G_addLb(cellBg, ccp(cellWidth-100, posY), getlocal("activity_hadReward"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ownedColor})
        end

        posX = 110

        local taskStr, curNum, taskNum = chapterTaskVoApi:getChapterTaskNameStr(taskCfg,taskVo,isCur)

        local taskProgressLb = GetTTFLabel(getlocal("super_weapon_challenge_troops_schedule",{FormatNumber(curNum),FormatNumber(taskNum)}),fontSize)
        
        local taskW = cellWidth - posX - 140 - taskProgressLb:getContentSize().width
        local taskLb = GetTTFLabel(taskStr,fontSize)
        if taskLb:getContentSize().width > taskW then
            taskLb=GetTTFLabelWrap(taskStr,fontSize,CCSizeMake(taskW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        end
        taskLb:setAnchorPoint(ccp(0,0.5))
        taskLb:setPosition(posX,posY + 30)
        cellBg:addChild(taskLb,6)

        taskProgressLb:setAnchorPoint(ccp(0,0.5))
        taskProgressLb:setPosition(posX + taskLb:getContentSize().width,taskLb:getPositionY())
        cellBg:addChild(taskProgressLb)

        posY = posY - 20

        local showReward = FormatItem(taskCfg.r,nil,true)
        local iconSize = 50
        -- 检查tableview是否滑动
        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        for k,v in pairs(showReward) do
            local icon=G_getItemIcon(v,iconSize,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setPosition(ccp(posX,10))
            icon:setAnchorPoint(ccp(0,0))
            cellBg:addChild(icon)

            local numLb = GetTTFLabel("x"..FormatNumber(v.num),25)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(ccp(G_getW(icon)-2, 2))
            icon:addChild(numLb)

            posX = posX + iconSize*0.8 + 20
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function chapterTaskDialog:checkTipLb()
    if self.tipsLb==nil then
        self.tipsLb=G_addWrapLb(self.bgLayer, ccp(20, 350), getlocal("newUI_speed_lb33"), G_getLS(22,18), 600, {anchorCcp=ccp(0,0.5), lbType="center"})
    end
    if self.curIdx>chapterTaskVoApi:getChapterIndex() then
        self.tipsLb:setVisible(true)
    else
        self.tipsLb:setVisible(false)
    end
end

function chapterTaskDialog:updateUI()
    self.guideIdx = nil
    self.taskCfg=chapterTaskVoApi:getChapterTaskCfg_sort(self.curIdx)

    local str=getlocal("task_tab3_fb_lab4",{self.curIdx}).." "..getlocal("chapterTask_chapterName_"..self.curIdx)
    self.chapterNameLb:setString(str)
    self.rdLb:setString(getlocal("chapterTask_rdLb"..self.curIdx))

    local recordPoint=self.listTv:getRecordPoint()
    self.listTv:reloadData()
    self.listTv:recoverToRecordPoint(recordPoint)

    local canDraw=false
    if self.boxBtn and self.curIdx==chapterTaskVoApi:getChapterIndex() then
        canDraw=chapterTaskVoApi:checkIfTaskFinishedAll()
    end
    if canDraw then
        if self.boxEff==nil then
            self.boxEff=G_addOneEff(self.boxBtn, ccp(G_getW(self.boxBtn)*0.5, G_getH(self.boxBtn)*0.5), 12, "chapterTask_eff_box", {delay = 0.08, childNum=1})

            E_addEff1(self.boxBtn)
        end
    else
        if self.boxEff then
            self.boxEff:stopAllActions()
            self.boxEff:removeFromParentAndCleanup(true)
            self.boxEff=nil
        end

        self.boxBtn:stopAllActions()
        self.boxBtn:setRotation(0)
    end

    self.boxBtn:setAnchorPoint(ccp(100,100))
    self.lbBkg:setAnchorPoint(ccp(100,100))
    if self.curIdx>=chapterTaskVoApi:getChapterIndex() then
        self.boxBtn:setAnchorPoint(ccp(0.5, 0.5))
        self.lbBkg:setAnchorPoint(ccp(0.5, 0.5))
    end

    self:setChapterSp()
    self:checkTipLb()
    self.tv:reloadData()

    if canDraw == true and self.guideIdx == nil then
        self.guideIdx = 2
    end
    self:showGuide()
end

function chapterTaskDialog:showGuide()
    if self.guideIdx then
        chapterTaskVoApi:setCurIdx("chapterTaskDialog")
        chapterTaskGuide:toNextStep({index=self.guideIdx},bid,1,curIdx)
    end
end
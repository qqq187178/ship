hcgcCleanPanel = smallDialog:new()
function hcgcCleanPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 560

    G_ap("public/hcgc/hggc_icon")
    return nc
end


function hcgcCleanPanel:dispose()
    G_rp("public/hcgc/hggc_icon")
    self.thisW = nil
    self.thisH = nil

    if G_getCache("hcgc_task_guid3")=="true" then
        G_setCache("hcgc_task_guid3", "false")
        hcgcGuide:toNextStep(3, 1, "hcgc_task_guid3")
    end
end

function hcgcCleanPanel:init(layerNum, tCfg, callFun)
    
    self.layerNum = layerNum
    self.tCfg=tCfg
    self.callFun=callFun

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(hcgcVoApi:getTaskName(tCfg), 23)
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
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()self:close()portScene:showHcFX()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    self.touchDialogBg=touchDialogBg
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

function hcgcCleanPanel:initTableView()
    local iconBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-55), "hggc_smallBkg.png", {anchorCcp=ccp(0.5,1), opacity=155}) 

    local curIdx=hcgcVoApi:getCurTask1Idx()
    local needTb=FormatItem(self.tCfg.need)
    local itemW1=120
    local midW1=50
    local len1=#needTb
    local sx=G_getCenterSx(G_getW(iconBkg), itemW1, len1, midW1)
    local canDraw=self.tCfg.index==curIdx

    local nameStr=""
    for k,v in pairs(needTb) do
        nameStr=nameStr.." "..v.name

        local icon=G_addItem(iconBkg, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1), G_getH(iconBkg)*0.5+20), itemW1, v, {anchorCcp=ccp(0.5,0.5), touchNum=5})
        icon:setScale(itemW1/G_getW(icon))

        local curNum=hcgcVoApi:findCellNum(v.key)
        local color= curNum<v.num and G_ColorRed or G_ColorEquipGreen
        G_addLb(iconBkg, ccp(sx+(k-1)*(itemW1+midW1),60), curNum.."/"..v.num, 20, {fColor=lbColor, anchorCcp=ccp(0.5,0.5), fColor=color})

        if curNum<v.num then
            canDraw=false
        end
    end

    local sy=self.thisH-G_getH(iconBkg)-20
    local backSprie=G_addScale9Sp(self.bgLayer, ccp(5,120), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-10,160), {anchorCcp=ccp(0,0)} )
    local mBkg2=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("award"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    -- G_addLb(cell, ccp(self.thisW*0.5, sy), getlocal("award"), 20, {anchorCcp=ccp(0.5,1)})
    
    local getTb=FormatItem(self.tCfg.r)
    local itemW1=100
    local midW1=50
    local len1=#getTb
    local sx=G_getCenterSx(G_getW(backSprie), itemW1, len1, midW1)
    for k,v in pairs(getTb) do
        G_addItem(backSprie, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1), 20), itemW1, v, {anchorCcp=ccp(0.5,0), touchNum=5, isShowNum=true})
    end

    local tix=hcgcVoApi:getCurTask1Idx()
    local cfg=mergeFactoryCfg.taskList1[tix]
    local homeLevel=buildingVoApi:getBuildiingVoByBId(1).level
    if cfg.type==1 and cfg.building==12 and homeLevel<13 then
        local function gotoFun()
            self:close()
            G_goToDialog("centerBuild",3,true)
        end
        local tipStr = getlocal("hcgc_qs_need_build_lv", {homeLevel, 13})
        G_addLb(self.bgLayer, ccp(self.thisW*0.5, 110), tipStr, 22, {anchorCcp=ccp(0.5,1), fColor=G_ColorRed})

        local btnX=self.thisW*0.5
        G_addBtn(self.bgLayer, self.layerNum, ccp(btnX, 20), getlocal("activity_heartOfIron_goto"), "newUI_btn3.png","newUI_btn3.png", gotoFun, {anchorCcp=ccp(0.5,0)})
    
        do return end
    end

    local function unlockFun()
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local oldCfg=G_clone(self.tCfg)
                hcgcVoApi:refreshData(sData.data.mergefactory)

                FormatItem2(self.tCfg.r, true, true)
                
                if self.callFun then
                    self.callFun()
                end
                -- FormatItem2(self.tCfg.r, true, true)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_qs_success"),28)

                if hcgcVoApi:getCurTask1Idx()==5 then
                    -- G_setCache("hcgc_task_guid2", "true")
                elseif hcgcVoApi:getCurTask1Idx()==6 then
                    G_setCache("hcgc_task_guid3", "true")
                end

                if G_getCache("hcgc_task_guid4")=="true" then
                    G_setCache("hcgc_task_guid4", "false")
                end

                if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfOpenChapter2 then
                    if newGuidMgr:checkIfOpenChapter2()==true then
                        
                        storyScene:setShow(1)
                        local sid=checkPointVoApi:getUnlockNum()
                        local storyMapDialog,checkPointTab=storyScene:getStoryMap(sid)
                        local dialog=storyMapDialog:init(self.layerNum+1,checkPointTab,true)
                        sceneGame:addChild(dialog,self.layerNum+1)
                    end
                end

                if oldCfg.type==4 then
                    self:playHCEff(oldCfg)
                else
                    self:close()
                    portScene:showHcFX()
                end
                hcgcVoApi:checkTaskGuid_n2()
            end
        end
        
        for k,v in pairs(needTb) do
            hcgcVoApi:delTaskCell(v.key, v.num)
        end
        local tb, taskInfo=hcgcVoApi:sendCacheData()
        socketHelper:mergefactory_task1(tb, taskInfo, onRequestEnd)
    end

    local function gotoFun()
        self:close()
        hcgcVoApi:showDialog()
    end

    if canDraw==false then
        local tipStr = getlocal("hcgc_qs_need_item_hc", {nameStr})
        G_addLb(self.bgLayer, ccp(self.thisW*0.5, 110), tipStr, G_getLS(20,16), {anchorCcp=ccp(0.5,1), fColor=G_ColorRed})
    end
    local btnX=self.thisW*0.5
    G_addBtn(self.bgLayer, self.layerNum, ccp(btnX, 20), canDraw==true and getlocal("daily_scene_get") or getlocal("activity_heartOfIron_goto"), "newUI_btn3.png","newUI_btn3.png", canDraw==true and unlockFun or gotoFun, {anchorCcp=ccp(0.5,0)})
end

function hcgcCleanPanel:playHCEff(oldCfg)
    sceneGame:reorderChild(self.dialogLayer, 1)
    -- 隐藏面板
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.touchDialogBg:setOpacity(0)

    local msp=nil
    local bx=G_SW*0.5
    local by=200
    local sx=bx+142
    local sy=by+41
    local ex=40
    local ey=230

    local mapScale = 1
    if portScene and portScene.sceneSp then
        mapScale = portScene.sceneSp:getScale()
    end
    -- local curIdx=hcgcVoApi:getCurTask1Idx()
    -- local tCfg=mergeFactoryCfg.taskList1[curIdx]
    local tCfg=oldCfg
    portScene:focus(bx-tCfg.location[1]*mapScale, by-tCfg.location[2]*mapScale)

    -- 隐藏地图上的残骸，添加新的残骸替代，好做特效
    portScene:hideHcFX()
    local chSp=G_addSp(self.touchDialogBg, ccp(bx,by), "hcgc_ch.png", {anchorCcp=ccp(0.5,0.5), scale=mapScale})
    local shipSp=G_addSp(self.touchDialogBg, ccp(G_SW+600,-300), "hcgc_chBoat.png", {anchorCcp=ccp(0.5,0.5)})

    local function overFun()
        self:close()
        portScene:showHcFX()
    end
    
    local function shipOut()
        G_addOneEff(self.touchDialogBg, ccp(ex,ey), 9, "hhcgc_q", {anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})

        E_moveTo(shipSp, ccp(bx-300, by+300), 1)
        E_fadeOut(shipSp, 1, overFun)
    end

    local function flyLight()
        local effSp=G_addOneEff(self.touchDialogBg, ccp(sx-142,sy+41), 10, "hcgc_fl", {anchorCcp=ccp(0.5,0.5), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})

        local disNum=G_getDistance(ex, ey, sx, sy)/10
        local acArr = CCArray:create()
        local bezier=ccBezierConfig()
        bezier.controlPoint_1=ccp(sx-200,sy+200)
        bezier.controlPoint_2=ccp(sx-300,sy+200)
        bezier.endPosition=ccp(ex, ey)

        local bezierForward=CCBezierTo:create(0.1*9, bezier)
        acArr:addObject(bezierForward)
        local seq = CCSequence:create(acArr)
        effSp:runAction(seq)

        E_dealyFun(shipSp, 1, shipOut)
    end

    local function showLight()
        sceneGame:reorderChild(self.dialogLayer, 3)
        E_fadeOut(chSp, 0.1*6)
        G_addOneEff(self.touchDialogBg, ccp(bx, by), 6, "hcgc_chEff", {isOne=true, callBack=flyLight, blendInfo={GL_SRC_ALPHA, GL_ONE}})
    end

    local function shipIn()
        E_moveTo(shipSp, ccp(bx+63, by+33), 2, showLight)
    end
    shipIn()

    
    
end

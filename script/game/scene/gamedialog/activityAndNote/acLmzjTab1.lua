acLmzjTab1=commonDialog:new()

function acLmzjTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.sitChildNum = 200
    self.peopleChildNum = 100
    self.portChildNum = 50

    self.speed_move_ship=0.2
    self.speed_move_people=0.1

    self.lty = 80
    self.gameLeft = 40
    self.gameright = 600
    self.gameBottom = G_SH-870
    self.gameTop = G_SH-415

    -- 小人坐标
    self.peoplePosTb = {ccp(320, G_SH-210), ccp(320, G_SH-190), ccp(345, G_SH-180), ccp(370, G_SH-180), ccp(395, G_SH-180), ccp(420, G_SH-180), ccp(445, G_SH-180), ccp(470, G_SH-180), ccp(495, G_SH-180), ccp(520, G_SH-180), ccp(545, G_SH-180), ccp(560, G_SH-170), ccp(560, G_SH-150)}
    -- 港口坐标
    self.portPosTb = {ccp(270, self.gameTop+100), ccp(320, self.gameTop+100), ccp(370, self.gameTop+100), ccp(420, self.gameTop+100), ccp(470, self.gameTop+100), ccp(520, self.gameTop+100)}
    -- 港口进港点
    self.gPosTb = {ccp(230, self.gameTop), ccp(290, self.gameTop), ccp(330, self.gameTop), ccp(380, self.gameTop), ccp(430, self.gameTop), ccp(470, self.gameTop)}
    -- 船座位
    self.sitPosTb = {
        {ccp(250, G_SH-330), ccp(280, G_SH-320), ccp(260, G_SH-305), ccp(290, G_SH-295)},
        {ccp(245, G_SH-340), ccp(275, G_SH-330), ccp(255, G_SH-320), ccp(285, G_SH-310), ccp(265, G_SH-295), ccp(290, G_SH-285)},
        {ccp(265, G_SH-360), ccp(245, G_SH-350), ccp(275, G_SH-342), ccp(250, G_SH-335), ccp(284, G_SH-320), ccp(255, G_SH-320), ccp(290, G_SH-303), ccp(263, G_SH-305), ccp(295, G_SH-287), ccp(273, G_SH-288)},
    }

    return nc
end

function acLmzjTab1:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    local vo = acLmzjVoApi:getAcVo()
    local cfg = acLmzjVoApi:getCfg()
    local st, et = vo.st, vo.et
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH - 90), str, G_getLS(22,18), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center"})

    local paramTb = {{}, {}, {cfg.barrier[1].free}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-10, G_SH-110), 9, "ac_lmzj_tab1_info", {touchNum=6,anchorCcp=ccp(1,0.5), childNum=5,paramTb=paramTb})

    self.touchMask = G_addScale9Sp(self.bgLayer, ccp(9999,0), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=0,layerNum=self.layerNum+1,touchNum=5,callFun=function()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aclmzj_game_wait"),30)
        end, childNum=99999})

    self.touchMask2 = G_addScale9Sp(self.bgLayer, ccp(9999,0), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=0,layerNum=self.layerNum+1,touchNum=5,callFun=function()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aclmzj_game_wait"),30)
        end, childNum=99999})

    local perfectY = G_SH-450
    local function touchLayerHandler(eventType,x,y,touch)
        if eventType=="began" then
            return true
        elseif eventType=="moved" then
        elseif eventType=="ended"  then
            print("click....", self.gameNode)
            if self.gameNode then
                for k,v in pairs(self.allShipTb) do
                    local canMove = self:getClkShip(x, y, k)
                    print("canMove...", canMove)
                    if canMove then
                        -- self:checkShipColor()
                        self:showTouchMask()
                        local clkShip = table.remove(self.allShipTb, k, 1).shipSp
                        self:setCacheData()
                        self:shipMove(clkShip, k)
                        return
                    end
                end
            end
        end
    end
    local touchLayer=CCLayer:create()
    self.bgLayer:addChild(touchLayer,5)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(touchLayerHandler,false,-(self.layerNum-1)*20-2,false)
    touchLayer:setContentSize(CCSizeMake(G_SW, self.gameTop-self.gameBottom))
    touchLayer:setPosition(0, self.gameBottom)

    -- G_addScale9Sp(touchLayer, ccp(0,0), "common_cellBkg.png", CCRect(14,14,1,1), CCSizeMake(G_SW, G_getH(touchLayer)), {anchorCcp=ccp(0,0), opacity=150} )

    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            self.curChapterId = sData.data.game and sData.data.game.chapterId
            self.selectId = self.curChapterId or 1
            self:refreshUi_selectChapter()
        end
    end
    socketHelper:lmzj_getData(reqCallBack)
    return self.bgLayer
end

function acLmzjTab1:getClkShip(x, y, shipIdx)
    local isClk = G_isPointInPolygon(x, y, self.allShipTb[shipIdx].rect)
    print("是否点击了该船..", isClk)
    if isClk==true then
        local clkRect = self.allShipTb[shipIdx].rect
        local clkSp = self.allShipTb[shipIdx].shipSp
        local curR = clkSp:getRotation()
        local curPos = self.allShipTb[shipIdx].pos
        local inObj = {}

        local getR = curR
        for k,v in pairs(self.allShipTb) do
            if k~=shipIdx then
                -- state 1 left 2 mid 3 right
                local function checkLine(state)
                    local fPos = ccp(G_getPx(v.shipSp), G_getPy(v.shipSp))
                    local jx,jy
                    local x5,y5,x6,y6
                    if curR==52 or curR==232 then
                        local x1,y1 = G_midpoint(clkRect[1][1], clkRect[1][2], clkRect[2][1], clkRect[2][2])
                        local x2,y2 =G_midpoint(clkRect[3][1], clkRect[3][2], clkRect[4][1], clkRect[4][2])
                        getR = -142
                        if state==1 then
                            x1,y1 = clkRect[1][1], clkRect[1][2]
                            x2,y2 = clkRect[4][1], clkRect[4][2]
                        elseif state==3 then
                            x1,y1 = clkRect[2][1], clkRect[2][2]
                            x2,y2 = clkRect[3][1], clkRect[3][2]
                        end
                        local x3,y3 = v.rect[1][1], v.rect[1][2]
                        local x4,y4 = v.rect[2][1], v.rect[2][2]
                        if curR==52 then
                            x3,y3 = v.rect[3][1], v.rect[3][2]
                            x4,y4 = v.rect[4][1], v.rect[4][2]
                            getR = 38
                        end
                        local mx,my = G_line_intersection(x1, y1, x2, y2, x3, y3, x4, y4)
                        -- 交点在目标内部
                        if mx>=math.min(x3, x4) and mx<=math.max(x3, x4) then
                            -- 确保点是在前进方向而不是反方向
                            if curR==52 and my>curPos.y then
                                jx=mx
                                jy=my
                            elseif curR==232 and my<curPos.y then
                                jx=mx
                                jy=my
                            end
                        end
                    else
                        local x1,y1 = G_midpoint(clkRect[1][1], clkRect[1][2], clkRect[4][1], clkRect[4][2])
                        local x2,y2 =G_midpoint(clkRect[2][1], clkRect[2][2], clkRect[3][1], clkRect[3][2])
                        getR = -38
                        if state==1 then
                            x1,y1 = clkRect[1][1], clkRect[1][2]
                            x2,y2 = clkRect[2][1], clkRect[2][2]
                        elseif state==3 then
                            x1,y1 = clkRect[3][1], clkRect[3][2]
                            x2,y2 = clkRect[4][1], clkRect[4][2]
                        end
                        local x3,y3 = v.rect[1][1], v.rect[1][2]
                        local x4,y4 = v.rect[4][1], v.rect[4][2]
                        if curR==308 then
                            getR = 142
                            x3,y3 = v.rect[2][1], v.rect[2][2]
                            x4,y4 = v.rect[3][1], v.rect[3][2]
                        end
                        local mx,my = G_line_intersection(x1, y1, x2, y2, x3, y3, x4, y4)
                        -- 交点在目标内部
                        if mx>math.min(x3, x4) and mx<math.max(x3, x4) then
                            -- 确保点是在前进方向而不是反方向
                            if curR==308 and my>curPos.y then
                                jx=mx
                                jy=my
                            elseif curR==128 and my<curPos.y then
                                jx=mx
                                jy=my
                            end
                        end
                    end


                    print("abc....", shipIdx, k, jx, jy)
                    if jx and jy then
                        local curDis = G_getDistance(curPos.x, curPos.y, jx, jy)
                        if inObj.dis==nil or inObj.dis>curDis then
                            inObj = {shipInfo=v, dis=curDis, tPos=ccp(jx, jy), r=getR}
                            -- inObj = {shipInfo=v, dis=curDis, startPos=ccp(x5,y5), tPos=ccp(x6, y6)}
                        end
                    end
                end
                -- 看左线
                checkLine(1)
                -- 再来一遍，看中线
                checkLine(2)
                -- 再来一遍，看右侧线
                checkLine(3)
            end
        end
        if inObj.dis then
            print("dis.....", inObj.dis)
            -- 前方有阻碍

            clkSp:stopAllActions()
            clkSp:setPosition(curPos)
            G_addOneEff(clkSp, G_getC(clkSp), 10, "aclmzj_ship_noMove_eff", {delay = 0.1, childNum=2,blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=0.7})
            local mx,my = G_moveXY2(curPos.x, curPos.y, inObj.r, inObj.dis)--G_moveXY(curPos.x, curPos.y, inObj.tPos.x, inObj.tPos.y, inObj.dis)
            -- print("起始点", inObj.startPos.x, inObj.startPos.y, inObj.tPos.x, inObj.tPos.y, "距离", inObj.dis, "目标点", mx,my)
            local acArr=CCArray:create()
            local ccEaseOutMove1=CCEaseInOut:create(CCMoveTo:create(0.1, ccp(mx,my)),3)
            local ccEaseOutMove2=CCEaseOut:create(CCMoveTo:create(0.1, ccp(curPos.x, curPos.y)),3)
            acArr:addObject(ccEaseOutMove1)
            acArr:addObject(ccEaseOutMove2)
            local seq=CCSequence:create(acArr)
            clkSp:runAction(seq)
            return false
        end
        -- 点到了，前方也无阻碍
        G_addOneEff(clkSp, G_getC(clkSp), 10, "acLmzj_ship_waveEff", {delay = 0.1, childNum=-1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        return true
    end
    -- 没点到
    return false
end

function acLmzjTab1:shipMove(shipSp, shipIdx)
    local cfg = acLmzjVoApi:getCfg()
    local pathTb = self:getMovePath(shipSp)
    local acArr=CCArray:create()
    for k,v in pairs(pathTb) do
        if v.r~=(pathTb[k-1] and pathTb[k-1].r or shipSp:getRotation()) then
            local acRotate = CCRotateTo:create(self.speed_move_ship,v.r)
            acArr:addObject(acRotate)
        end
        local ccEaseOutMove=CCEaseOut:create(CCMoveTo:create(self.speed_move_ship, v.pos),3)
        acArr:addObject(ccEaseOutMove)
    end
    local scaleTo = CCScaleTo:create(self.speed_move_ship, 1, 1)
    acArr:addObject(scaleTo)
    local callFunc=CCCallFunc:create(function()
        local shipCfg = cfg.giftlist[shipSp.shipId]
        local color = self.chapterData.chapterCfg.shipTroops[shipIdx].color or shipCfg.color
        local portInfo = {shipSp = shipSp, sitTb = {}, sitNum = shipCfg.sitNum, color = color, hasShip=true, shipType=shipCfg.type}
        local freePortIdx = self:getFreePortIdx()
        -- 船移动到港口后，数据从船的配置里删除，添加到港口数据
        self.chapterData.portTb[freePortIdx] = portInfo
        table.remove(self.chapterData.chapterCfg.shipTroops, shipIdx, 1)
        self:refreshPort(freePortIdx, -1)
    end)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    shipSp:runAction(seq)
end

-- posIdx第几个停靠位置, showIdx -1进港全显示 -2出港全隐藏 >0哪个位置坐人
function acLmzjTab1:refreshPort(posIdx, showIdx)
    local portInfo = self.chapterData.portTb[posIdx]
    if showIdx==-1 then
        local posTb = self.sitPosTb[portInfo.sitNum==4 and 1 or (portInfo.sitNum==6 and 2 or 3)]
        for k,v in pairs(posTb) do
            local sitSp = G_addSp(self.gameNode, ccp(v.x + (posIdx-1)*50, v.y), "acLmzj_shipSit_0.png", {anchorCcp = ccp(0.5,0.5), childNum=self.sitChildNum-k})
            sitSp:setScale(0)
            E_scaleTo(sitSp, 0.6, self.speed_move_ship, function()
                table.insert(portInfo.sitTb, sitSp)
                if k==#posTb then
                    self:FindShipByPeople()
                end
            end)
        end
    end
end

-- 根据人找船
function acLmzjTab1:FindShipByPeople()
    if self.peopleTb[1]==nil then
        -- 胜利了，等船走完，回消息的地方处理胜利
        self:checkGameOver()
        return false
    end
    local color = self.peopleTb[1].color
    print("人找船，人颜色..............：", color)
    for k,v in pairs(self.chapterData.portTb) do
        print("ffff...", k, v.color, color)
        if v.color == color and v.hasShip==true then
            print("找到船：", k)
            -- 找到船，人上船
            table.remove(self.chapterData.chapterCfg.peopleColorTb, 1, 1)
            self.peopleLb:setString(#self.chapterData.chapterCfg.peopleColorTb)
            local pInfo = table.remove(self.peopleTb, 1, 1)
            self:movePeople(pInfo, k)
            -- 人上船后后面人移动补齐
            E_dealyFun(self.gameNode, self.speed_move_people, function()
                self:moveAllPeople()
            end)
            -- 所有人补齐后，下一个人上船
            -- E_dealyFun(self.gameNode, self.speed_move_people+0.1, function()
            --     findShip()
            -- end)
            return true
        end
    end
    self:hideTouchMask()
    self:checkGameOver()
end

function acLmzjTab1:showTouchMask()
    if self.touchMask then
        self.touchMask:setPositionX(0)
    end
end

function acLmzjTab1:hideTouchMask()
    if self.touchMask then
        self.touchMask:setPositionX(9999)
    end
end

-- 所有人员移动补齐空位
function acLmzjTab1:moveAllPeople(callFun)
    -- 所有人移动到自己位置
    for k,v in pairs(self.peopleTb) do
        local newPos = self.peoplePosTb[k]
        local oldPos = ccp(G_getPx(v.psp), G_getPy(v.psp))
        if oldPos.x~=newPos.x or oldPos.y~=newPos.y then
            if k==2 then
                local mPos = oldPos
                mPos.x = newPos.x
                E_moveTo(v.psp, mPos, self.speed_move_people*0.5, function()
                    G_changeSprite(v.psp, "acLmzj_people"..v.color..".png")
                    E_moveTo(v.psp, newPos, 0.05)
                end)
            elseif k==11 then
                local mPos = oldPos
                mPos.y = newPos.y
                E_moveTo(v.psp, mPos, self.speed_move_people*0.5, function()
                    G_changeSprite(v.psp, "acLmzj_people"..v.color..v.color..".png")
                    E_moveTo(v.psp, newPos, 0.05)
                end)
            elseif k==1 or k==11 or k==12 or k==13 then
                E_moveTo(v.psp, newPos, 0.1)
            else
                -- E_moveTo(v.psp, newPos, 0.1)
                v.psp:setOpacity(0)
                G_addOneEff(v.psp, getCenterPoint(v.psp), 4, "acLmzj_p"..v.color.."_eff", {delay = self.speed_move_people/4, isblend=false, callBack=function()
                        v.psp:setPosition(newPos)
                        v.psp:setOpacity(255)
                end, isOne=true})
            end
        end
    end
    E_dealyFun(self.bgLayer, self.speed_move_people, function()
        print("队列少人刷新出来补齐")
        local pNum = SizeOfTable(self.peopleTb)
        if pNum<13 then
            -- 每次走一个人都会调这里，理论上只是补齐对位最后一人
            for i=pNum+1,13 do
                local colorId = self.chapterData.chapterCfg.peopleColorTb[i]
                if colorId~=nil then
                    local peopic = "acLmzj_people"..colorId..colorId..".png"
                    if i==1 or i==2 or i==12 or i==13 then
                        peopic = "acLmzj_people"..colorId..".png"
                    end
                    local psp = G_addSp(self.gameNode, ccp(self.peoplePosTb[i].x, self.peoplePosTb[i].y), peopic, {anchorCcp = ccp(0.5, 0.5)})
                    table.insert(self.peopleTb, {
                        psp = psp,
                        color = colorId,
                    })
                end
            end
        end
        for k,v in pairs(self.peopleTb) do
            v.psp:getParent():reorderChild(v.psp, self.peopleChildNum-k)
        end
        if callFun then
            callFun()
        end
    end)
end

function acLmzjTab1:movePeople(peopleInfo, protIdx)
    -- 因为动画是延迟的, G_SH-所以先把数据即时处理掉, G_SH-并保存处理前的数据保持动画播放
    local portInfo = self.chapterData.portTb[protIdx]
    local curSitNum = portInfo.sitNum
    print("上船座位：", curSitNum)
    portInfo.sitNum = portInfo.sitNum - 1
    if curSitNum-1<=0 then
        print("船装满了")
        self.chapterData.portTb[protIdx].hasShip = false --清空港口数据
    end
    -- 人移动到船
    E_moveTo(peopleInfo.psp, ccp(G_getPx(portInfo.shipSp), G_getPy(portInfo.shipSp)), self.speed_move_people, function()
        -- 人缩小
        -- E_scaleTo(peopleInfo.psp, 0, 0.1, function()
            peopleInfo.psp:removeFromParentAndCleanup(true)
            peopleInfo.psp = nil
            peopleInfo = nil
            -- 座位变色
            local sitSp = portInfo.sitTb[curSitNum]
            local newSp = G_addSp(sitSp, G_getC(sitSp), "acLmzj_shipSit_"..portInfo.color..".png", {anchorCcp = ccp(0.5,0.5)})
            newSp:setOpacity(0)
            E_fadeIn(newSp, self.speed_move_people, function()
                if curSitNum-1<=0 then
                    self:removeShip(portInfo, self.gPosTb[protIdx])
                else
                    self:FindShipByPeople()
                end
            end)
        -- end)
    end)
end


function acLmzjTab1:checkShipColor()
    local vo = acLmzjVoApi:getAcVo()
    if vo.start then
        local colorNumTb = G_clone(vo.start[2])
        local voNumTb = vo.start and vo.start[3] or {}
        for k,v in pairs(voNumTb) do
            colorNumTb[k] = colorNumTb[k] - v
        end
        print("colorNumTb...")
        G_dayin(colorNumTb)
        for k,v in pairs(self.chapterData.portTb) do
            if v.hasShip==true and v.color then
                colorNumTb[v.color] = colorNumTb[v.color] - 1
            end
        end

        local shipTb = self.chapterData.chapterCfg.shipTroops
        for k,v in pairs(shipTb) do
            colorNumTb[v.color] = colorNumTb[v.color] - 1
        end

        local isF = false
        for k,v in pairs(colorNumTb) do
            if v~=0 then
                isF = true
            end
        end
        print("colorNumTb...2")
        G_dayin(colorNumTb)

        if isF==true then
            -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aclmzj_error2"),30)
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("aclmzj_error2"),nil,self.layerNum+1,nil,function()end)
            return
        end
    end
end

function acLmzjTab1:removeShip(portInfo, firstPos)
    local vo = acLmzjVoApi:getAcVo()
    local sitTb = portInfo.sitTb
    for k,v in pairs(sitTb) do
        -- E_scaleTo(v, 0, 0.1, function()
            v:removeFromParentAndCleanup(true)
            v=nil
        -- end)
    end
    local acArr=CCArray:create()
    local acDelay = CCDelayTime:create(self.speed_move_people)
    local ccEaseOutMove1=CCEaseOut:create(CCMoveTo:create(self.speed_move_ship, firstPos),3)
    local acRotate = CCRotateTo:create(self.speed_move_ship,90)
    local ccEaseOutMove2=CCEaseOut:create(CCMoveTo:create(self.speed_move_ship, ccp(self.gameright, self.gameTop)),3)
    local scaleTo = CCScaleTo:create(self.speed_move_ship, 0, 0)
    acArr:addObject(acDelay)
    acArr:addObject(ccEaseOutMove1)
    acArr:addObject(acRotate)
    acArr:addObject(ccEaseOutMove2)
    acArr:addObject(scaleTo)
    -- acArr:addObject(scaleTo)
    local callFunc=CCCallFunc:create(function()
        local curPro = self:getCurProNum()/100
        local function reqCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.lmzj then
                    acLmzjVoApi:updateData(sData.data.lmzj)
                    FormatItem2(sData.data.lmzj.reward, true, true)
                end
                portInfo.shipSp:removeFromParentAndCleanup(true)
                portInfo.shipSp = nil
                self:updateChapterData()
                self:setCacheData()
                self:updateProUi()
                self:FindShipByPeople()
            end
        end
        socketHelper:lmzj_addship(portInfo.color, curPro, reqCallBack)
    end)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    portInfo.shipSp:runAction(seq)
end

function acLmzjTab1:checkGameOver()
    if self:getFreePortIdx()==nil then
        -- 港口停满了，失败
        local function showFail()
            self:hideTouchMask()
            self:showResult(false)
        end
        local freeNum,buyNextNeedGold = acLmzjVoApi:getFreePortNumByChapter(self.selectId)
        local function unlockPort()
            local function reqCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.lmzj then
                    acLmzjVoApi:updateData(sData.data.lmzj)
                    table.remove(self.portLockSpTb, 1, 1):removeFromParentAndCleanup(true)
                    playerVoApi:setGems(playerVoApi:getGems()-buyNextNeedGold)
                end
            end
            if playerVoApi:getGems()>=buyNextNeedGold then
                socketHelper:lmzj_buyslot(self.selectId, reqCallBack) 
            else
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("notEnoughGem"),nil,self.layerNum+1,nil,showFail)
            end
        end
        -- 有未解锁港口
        local isHasNilPort = false
        for k,v in pairs(self.chapterData.portTb) do
            if v.hasShip==nil or v.hasShip==false then
                isHasNilPort=true
            end
        end
        if isHasNilPort==true then
            -- local freeNum,buyNextNeedGold = acLmzjVoApi:getFreePortNumByChapter(self.selectId)
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),unlockPort,getlocal("dialog_title_prompt"),getlocal("aclmzj_game_result_unlock_port", {buyNextNeedGold}),nil,self.layerNum+1,nil,nil,showFail,getlocal("confirm"),getlocal("cancel"))
        else
            showFail()
        end
        
        return true
    elseif self.peopleTb[1]==nil then
        local shipOver = true
        for k,v in pairs(self.chapterData.portTb) do
            if v.shipSp~=nil then
                shipOver=false
            end
        end
        if shipOver==true then
            -- 人走光了，胜利
            self:hideTouchMask()
            self:showResult(true)
        else
            print("虽然人走光了，但是船还没走完，等船走完")
        end
        return true
    end
    return false
end

function acLmzjTab1:showResult(isWin)
    print(isWin)
    local vo = acLmzjVoApi:getAcVo()
    self:setCacheData(true)
    if self.showResultIng==true then
        return
    end
    self.showResultIng = true
    local touchMask = G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=200,layerNum=self.layerNum+1,touchNum=2,callFun=function()end, childNum=99999})
    local bkgSp = G_addSp(touchMask, ccp(G_SW*0.5, G_SH*0.6), isWin and "acLmzj_successBkg.png" or "acLmzj_faileBkg.png", {anchorCcp = ccp(0.5,0.5)})
    local sx = G_getW(bkgSp)*0.5
    local sy = G_getH(bkgSp)*0.5
    local titleLb = G_addWrapLb(bkgSp, ccp(sx, sy-12), "", G_getLS(52, 25), 600, { anchorCcp = ccp(0.5, 0.5), lbType="center"})
    local titleLb2 = G_addWrapLb(bkgSp, ccp(G_getPx(titleLb)+2, G_getPy(titleLb)+2), "", G_getLS(52, 25),600, { anchorCcp = ccp(0.5, 0.5), childNum=2, lbType="center"})
    local descLb = G_addWrapLb(bkgSp, ccp(sx, sy-180), "", 20, 600, { anchorCcp = ccp(0.5, 0.5), lbType="center"})

    if isWin then
        titleLb:setColor(ccc3(68,32,3))
        titleLb:setString(getlocal("acLmzj_result_win"))
        titleLb2:setColor(ccc3(255,250,196))
        titleLb2:setString(getlocal("acLmzj_result_win"))
        descLb:setString(getlocal("acLmzj_result_desc_win"))
        local function nextFun()
            touchMask:removeFromParentAndCleanup(true)
            touchMask = nil
            self:refreshUi_selectChapter()
            self.showResultIng = false
        end
        G_addBtn(bkgSp, self.layerNum+1, ccp(sx, sy-280), getlocal("acLmzj_result_btn_next"), "newUI_btn5.png", "newUI_btn5.png", nextFun, {anchorCcp=ccp(0.5,0.5)})
    else
        titleLb:setColor(ccc3(28,34,40))
        titleLb:setString(getlocal("acLmzj_result_faile"))
        titleLb2:setColor(ccc3(229,234,235))
        titleLb2:setString(getlocal("acLmzj_result_faile"))
        descLb:setString(getlocal("acLmzj_result_desc_faile"))
        local function againFun()
            touchMask:removeFromParentAndCleanup(true)
            touchMask = nil
            self:refreshUi_selectChapter()
            self.showResultIng = false
        end
        G_addBtn(bkgSp, self.layerNum+1, ccp(sx, sy-280), getlocal("acLmzj_result_btn_faile"), "newUI_btn6.png", "newUI_btn6.png", againFun, {anchorCcp=ccp(0.5,0.5)})
    end
end

function acLmzjTab1:updateChapterData()

end

function acLmzjTab1:getCurProNum()
    local vo = acLmzjVoApi:getAcVo()
    local cfg = acLmzjVoApi:getCfg()
    local portShipNum = 0
    for k,v in pairs(self.chapterData.portTb) do
        if v.hasShip and  v.hasShip==true then
            portShipNum = portShipNum + 1
        end
    end
    local curProNum = math.floor((1-(#self.chapterData.chapterCfg.shipTroops+portShipNum)/#cfg.chapter[self.selectId].shipTroops)*1000+0.5)/10
    local maxProNum = (vo.b and vo.b[self.selectId] and vo.b[self.selectId][1] or 0)*100
    return curProNum,maxProNum
end

function acLmzjTab1:updateProUi()
    local vo = acLmzjVoApi:getAcVo()
    local cfg = acLmzjVoApi:getCfg()
    local barrierCfg = cfg.barrier[self.selectId]

    local curProNum,maxProNum = self:getCurProNum()    
    self.progress:setPercentage(curProNum)
    local ppstr = curProNum<maxProNum and curProNum.."/"..maxProNum or curProNum
    self.proLb:setString(getlocal("aclmzj_game_curPro", {ppstr}))

    -- local hertNum = 0
    for k,v in pairs(barrierCfg.star) do
        self.proTb[k].hertSp:setVisible(curProNum>=v*100)
        self.proTb[k].hertLb:setColor(curProNum>=v*100 and ccc3(255,211,230) or G_ColorWhite)
        -- if curProNum>=v*100 then
        --     hertNum = hertNum + 1
        -- end
    end
    -- print("hertNum....", hertNum, tonumber(self.perfectSp:getTag()))
    -- if self.perfectSp and tonumber(self.perfectSp:getTag())<1 and hertNum>0 then
    --     local perfectSp = G_addSp(self.perfectSp, ccp(0,0), "acLmzj_perfect.png", {anchorCcp = ccp(0, 0), childNum = 300})
    --     G_addWrapLb(perfectSp, ccp(G_getW(perfectSp)*0.5, 15), getlocal("acLmzj_btn_perfect"), G_getLS(18,14), 100, {anchorCcp=ccp(0.5,0), lbType="center"})
    --     local perfectItem = FormatItem((vo.isPay~=nil and vo.isPay>0) and barrierCfg.reward or barrierCfg.vipreward, true, true)[1]
    --     G_addItem(perfectSp, self.layerNum, ccp(G_getW(perfectSp)*0.5, 75), 60, perfectItem, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})
    -- end
end

function acLmzjTab1:getMovePath(shipSp)
    if shipSp==nil then
        return
    end
    local sx,sy=G_getPx(shipSp),G_getPy(shipSp)
    local r = shipSp:getRotation()

    -- 不知道为啥这两个角度算出来是返的, G_SH-手动切换下
    local r2 = r
    if r2==128 then
        r2=308
    elseif r2==308 then
        r2=128
    end

    if r2==52 then
        r2=38
    elseif r2==232 then
        r2=-142
    elseif r2==308 then
        r2 = -38
    elseif r2==128 then
        r2=142
    end
    local ix, iy = G_find_intersection_with_rectangle(sx, sy, r2, self.gameLeft, self.gameBottom, self.gameright, self.gameTop)
    
    local freeIdx = self:getFreePortIdx()
    local targetX = self.gPosTb[freeIdx].x
    local firstPath = {pos=ccp(ix,iy), r=r}
    local pathTb = {firstPath}
    for i=1,10 do
        local curPos = pathTb[i].pos
        local nextPath = self:getNextPath(curPos.x, curPos.y, targetX)
        
        table.insert(pathTb, nextPath)
        if nextPath.pos.x==targetX and nextPath.pos.y==self.gameTop then
            table.insert(pathTb, {pos=self.portPosTb[freeIdx], r=25})
            return pathTb
        end
    end
    print("出问题了, G_SH-没找到航线")
    return nil
end

function acLmzjTab1:getFreePortIdx()
    local freeNum = acLmzjVoApi:getFreePortNumByChapter(self.selectId)
    for k,v in pairs(self.chapterData.portTb) do
        if k<=freeNum and (v.hasShip==nil or v.hasShip==false) then
            return k
        end
    end
    
    if #self.chapterData.portTb<freeNum then
        return #self.chapterData.portTb+1
    end
    return nil
end

-- 获取船下一个落脚点信息
function acLmzjTab1:getNextPath(ix, iy, targetX)
    local pathInfo
    if ix==self.gameLeft and iy~=self.gameTop and iy~=self.gameBottom then
        pathInfo = {pos=ccp(self.gameLeft, self.gameTop), r=0}
    elseif ix==self.gameright and iy~=self.gameTop and iy~=self.gameBottom then
        pathInfo = {pos=ccp(self.gameright, self.gameTop), r=0}
    elseif iy==self.gameTop then
        pathInfo = {pos=ccp(targetX, self.gameTop), r=0}
        if ix>targetX then
            pathInfo.r = 270
        else
            pathInfo.r = 90
        end
    elseif iy==self.gameBottom then
        if ix<G_SW*0.5 then
            if ix==self.gameLeft then
                pathInfo = {pos=ccp(self.gameLeft, self.gameTop), r=0}
            else
                pathInfo = {pos=ccp(self.gameLeft, self.gameBottom), r=270}
            end
            
        else
            if ix==self.gameright then
                pathInfo = {pos=ccp(self.gameright, self.gameTop), r=0}
            else
                pathInfo = {pos=ccp(self.gameright, self.gameBottom), r=90}
            end
        end
    end
    return pathInfo
end

function acLmzjTab1:refreshUi_selectChapter(page)
    local vo = acLmzjVoApi:getAcVo()
    local cfg = acLmzjVoApi:getCfg()
    local page = page or self.curChapterId or self.pageDialog and self.pageDialog.page or vo.chapterId or 1
    page = math.max(1, page)
    self.selectId = page
    self:cleanNode()
    self.selectNode = CCNode:create()
    self.selectNode:setPosition(0,0)
    self.bgLayer:addChild(self.selectNode)

    G_addSp_noPlist(self.selectNode, "public/acLmzj/aclmzj_selectBkg.jpg", ccp(0,G_SH-self.lty), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    
    self.selectId = vo.chapterId or 1
    local pageLayerTb = {}
    local pageDialogTb = {}
    local barrierCfg = cfg.barrier[self.selectId]

    require "luascript/script/componet/pageDialog"
    self.pageDialog=pageDialog:new()

    local maxPage = math.max(2, math.min(vo.chapterId+1, #cfg.barrier))
    for i=1,maxPage do
        local layer=self:initPage(i)
        self.selectNode:addChild(layer,3)
        layer:setPosition(ccp(0,0))
        pageLayerTb[i]=layer
    end

    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(selectId)
        self.selectId = selectId
    end
    local leftBtnPos=ccp(40,G_SH-400)
    local rightBtnPos=ccp(G_SW-40,G_SH-400)
    self.pageDialog:create("panelItemBg.png",CCSizeMake(560,0),CCRect(20, 20, 10, 10),self.selectNode,ccp(20,300),self.layerNum,page,pageLayerTb,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,5,nil,"aclmzj_select_arrow_left.png",nil,{true,0,{0,0,true}})

    -- taskBtn
    local function showTaskFun()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLmzjTaskDialog"
        local openDialog=acLmzjTaskDialog:new(function()
            self:refreshUi_selectChapter()
        end)
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(768, 800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("task"),true,self.layerNum+1);
        sceneGame:addChild(vd,self.layerNum+1)
    end
    local taskBtn = G_addBtn(self.selectNode, self.layerNum, ccp(10, G_SH-660), "", "acLmzj_task.png", "acLmzj_task.png", showTaskFun, {anchorCcp=ccp(0,0.5)})

    if acLmzjVoApi:canReward() then
        G_addSp(taskBtn, ccp(taskBtn:getContentSize().width - 15, taskBtn:getContentSize().height - 15), "newNumBg.png",{scale=1, tag = 101})
    end

    -- pro
    local curStarNum = acLmzjVoApi:getAllChapterStar()
    local bkgSp = G_addScale9Sp(self.selectNode, ccp(0,G_SH-760), "common_cellBkg.png", CCRect(14,14,1,1), CCSizeMake(G_SW, 200), {anchorCcp=ccp(0,1), opacity=0} )
    G_addSp(bkgSp, ccp(50, 88), "aclmzj_select_hert.png", {anchorCcp = ccp(0.5,0)})
    local hertNumBkg = G_addSp(bkgSp, ccp(50, 88), "acLmzj_chapter_hertNumBkg.png", {anchorCcp = ccp(0.5,1)})
    G_addLb(hertNumBkg, G_getC(hertNumBkg), curStarNum, 20,{ anchorCcp = ccp(0.5, 0.5),childNum=5, fColor=ccc3(255,211,230)})
    
    local sy = 110
    local pw = 500
    AddProgramTimer(bkgSp,ccp(90+pw*0.5, sy),11,12,"","aclmzj_select_probkg.png","aclmzj_select_pro.png",13,1,1)
    local timerSpriteLv=tolua.cast(bkgSp:getChildByTag(11),"CCProgressTimer")

    local mid = pw/(#cfg.progress)
    for k,v in pairs(cfg.progress) do
        local sx = 90 + mid * k
        local isDraw = false
        for k2,v2 in pairs(vo.gr) do
            if v2==k then
                isDraw=true
            end
        end
        G_addSp(bkgSp, ccp(sx, sy+2), curStarNum>=v.star and "aclmzj_select_hub.png" or "aclmzj_select_hubBkg.png", {anchorCcp = ccp(0.5,0.5), childNum=8})
        local fColor = curStarNum>=v.star and ccc3(251,231,126) or ccc3(145,142,137)
        G_addLb(bkgSp, ccp(sx, sy+16), v.star, 22,{ anchorCcp = ccp(0.5, 0),childNum=5, fColor=fColor})
        -- local sItem = FormatItem(v.reward)[1]
        if curStarNum>=v.star and isDraw==false then
            G_addSp(bkgSp, ccp(sx+3, 50+19), "aclmzj_select_kuang.png", {anchorCcp = ccp(0.5,0.5), childNum=1})
            G_addSp(bkgSp, ccp(sx+3, 50+19), "aclmzj_select_kuang.png", {anchorCcp = ccp(0.5,0.5), childNum=5, opacity=1,layerNum=self.layerNum,touchNum=5,callFun=function()
                    local function reqCallBack(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.lmzj then
                            acLmzjVoApi:updateData(sData.data.lmzj)
                            FormatItem2(sData.data.lmzj.reward, true, true)
                            self:refreshUi_selectChapter()
                        end
                    end
                    socketHelper:lmzj_gressreward(k, reqCallBack)
            end})
        end
        -- G_addItem(bkgSp, self.layerNum, ccp(sx,50-5), 40, sItem, {anchorCcp = ccp(0.5,0),isShowNum=false,touchNum=3})
        G_addSp(bkgSp, ccp(sx+3, 50+19), "acLmzj_box.png", {anchorCcp = ccp(0.5,0.5), childNum=5,layerNum=self.layerNum,touchNum=4,callFun=function()
            G_showReward5(self.layerNum+1, CCSizeMake(540, 260), "",v.reward,getlocal("ac_jjhd_award"), 4, {showProNum=true})
        end,scale=0.5})
        if isDraw==true then
            -- G_addScale9Sp(bkgSp,ccp(sx, 50+20),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(40,40),{anchorCcp=ccp(0.5,0.5),childNum=6})
            G_addSp(bkgSp, ccp(sx+3, 50+19), "acLmzj_box2.png", {anchorCcp = ccp(0.5,0.5), childNum=5,layerNum=self.layerNum,touchNum=6,callFun=function() end,scale=0.5})
            G_addSp(bkgSp,ccp(sx, 50+20),"newUI_gou.png",{anchorCcp=ccp(0.5,0.5),childNum=6})
        end
        -- G_addLb(bkgSp, ccp(sx, 26-5), "x"..sItem.num, 20,{ anchorCcp = ccp(0.5, 0),childNum=5, fColor=fColor})

        if curStarNum>=v.star then
            if k==#cfg.progress then
                timerSpriteLv:setPercentage(100)
            else
                local addPro = (curStarNum-v.star)/(cfg.progress[k+1].star-v.star)*mid/530*100
                timerSpriteLv:setPercentage((mid*k)/530*100+addPro)
            end
        end
    end
end

function acLmzjTab1:initPage(pageNum)
    local vo = acLmzjVoApi:getAcVo()
    local cfg = acLmzjVoApi:getCfg()
    local pageLayer = CCLayer:create()
    local barrierCfg = cfg.barrier[pageNum]

    local canPlay = false
    local function startFun()
        local newData = acLmzjTab1:getNewCHapterData(pageNum)
        local function reqCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lmzj then
                acLmzjVoApi:updateData(sData.data.lmzj)
                self:updateChapterData()
                self.selectId = pageNum
                self:refreshUi_game(newData)
            end
        end

        if canPlay==true then
            local function starFun()
                if self.curChapterId~=nil then
                    self.selectId = pageNum
                    self:refreshUi_game()
                else
                    local shipTroops = newData.chapterCfg.shipTroops
                    -- 1红 2绿 3深蓝 4黄 5紫  6浅蓝 7橘黄 8粉
                    local colorTb = {0,0,0,0,0,0,0,0}
                    for k,v in pairs(shipTroops) do
                        local color = cfg.giftlist[v.id].color
                        colorTb[color] = colorTb[color] + 1
                    end
                    socketHelper:lmzj_start(pageNum, colorTb, reqCallBack)
                end
            end
            if self.curChapterId and self.curChapterId~=pageNum then
                local function resetFun()
                    if G_checkClickEnable()==false then
                        do return end
                    end
                    self:setCacheData(true)
                    starFun()
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),resetFun,getlocal("dialog_title_prompt"),getlocal("acLmzj_chapter_reset_tips", {self.curChapterId}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                return
            end
            starFun()
        end
    end
    local cBkg = G_addSp(pageLayer, ccp(320,G_SH-160), "aclmzj_chapterBkg.png", {anchorCcp = ccp(0.5, 1), layerNum=self.layerNum, touchNum=5, callFun=startFun})

    local proNum = vo.b and vo.b[pageNum] and vo.b[pageNum][1] or 0
    G_addLb(cBkg, ccp(G_getW(cBkg)*0.5, G_getH(cBkg)-36), getlocal("acLmzj_gq_lb", {pageNum}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    G_addLb(cBkg, ccp(G_getW(cBkg)*0.5, 50), getlocal("acLmzj_wc_lb", {proNum*100}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,247,217)})

    if self.curChapterId and self.curChapterId==pageNum then
        G_addWrapLb(cBkg, ccp(G_getW(cBkg)*0.5, 80), getlocal("aclmzj_chapter_cur"), G_getLS(20,16), 260, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,247,217), lbType="center"})
    end
    
    if pageNum>1 and acLmzjVoApi:getStarByChapter(pageNum-1)<barrierCfg.needstar then
        -- 需前一关解锁
        local lbBkg = G_addSp(cBkg, ccp(G_getW(cBkg)*0.5,-100), "acLmzj_chapter_unlockBkg.png", {anchorCcp = ccp(0.5, 0.5)})
        G_addLb(lbBkg, G_getC(lbBkg), getlocal("acLmzj_chapter_unlock_need_star", {barrierCfg.needstar}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor = ccc3(251,74,64)})
    elseif vo.v==nil or vo.v<pageNum then
        local needItemNum = FormatItem(barrierCfg.unlock)[1].num
        -- 需道具解锁
        local unlockBtn = G_addSp(cBkg, ccp(G_getW(cBkg)*0.5,-100), "acLmzj_chapter_unlockBtn.png", {anchorCcp = ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=5, callFun=function()
                local function reqCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.lmzj then
                        acLmzjVoApi:updateData(sData.data.lmzj)
                        self:refreshUi_selectChapter()
                    end
                end
                if vo.a4>=needItemNum then
                    local function resetFun()
                        if G_checkClickEnable()==false then
                            do return end
                        end
                        socketHelper:lmzj_unlock(reqCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),resetFun,getlocal("dialog_title_prompt"),getlocal("acLmzj_chapter_unlock_tips"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                end
            end})
        G_addLb(unlockBtn, ccp(G_getW(unlockBtn)*0.5, 45), getlocal("activity_fbReward_unlock"), 22, {anchorCcp = ccp(0.5, 0.5)})

        G_addSp(unlockBtn, ccp(G_getW(unlockBtn)*0.5-25, 0), "acLmzj_item_icon_a4.png", {anchorCcp = ccp(1, 0.5), scale=0.4})
        local costLb = G_addLb(unlockBtn, ccp(G_getW(unlockBtn)*0.5-20, 0), vo.a4.."/"..needItemNum, 22, {anchorCcp=ccp(0,0.5), fColor = vo.a4<needItemNum and G_ColorRed})
        local getway1 = function()
            vo.getWayItemIdx = 4
            require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
            local td = acFhjtbGetDiceSD:new()
            local params = {layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, dataTb={acType="lmzj", wayTb=cfg.getway4, noTouch=true}}
            td:init(params)
        end
        G_addBtn(unlockBtn,self.layerNum,ccp(G_getPx(costLb)+G_getW(costLb)+5, 0),"","ac_qsjc_plus.png","ac_qsjc_plus.png",getway1,{anchorCcp=ccp(0,0.5)})
    else
        canPlay = true
        -- 关卡进度
        local proCellBkg = G_addSp(cBkg, ccp(G_getW(cBkg)*0.5,-100), "aclmzj_select_hertNumBkg.png", {anchorCcp = ccp(0.5, 0.5)})
        AddProgramTimer(proCellBkg,ccp(G_getW(proCellBkg)*0.5, G_getH(proCellBkg)*0.5),11,22,"","acLmzj_chapter_probkg.png","acLmzj_chapter_pro.png",33)
        local progress = tolua.cast(proCellBkg:getChildByTag(11),"CCProgressTimer")
        progress:setPercentage(proNum*100)
        local pw = G_getW(progress)

        for k,v in pairs(barrierCfg.star) do
            G_addSp(progress, ccp(pw*v, 0), "aclmzj_select_hertBkg.png", {anchorCcp = ccp(0.5, 0), scale=0.5})
            local hertSp = G_addSp(progress, ccp(pw*v, 0), "aclmzj_select_hert.png", {anchorCcp = ccp(0.5, 0), scale=0.5})
            local hertLb = G_addLb(progress, ccp(pw*v, 0), (v*100).."%", 18, {anchorCcp=ccp(0.5,1), fColor=ccc3(255,211,230)})
            hertSp:setVisible(proNum>=v)
            hertLb:setColor(proNum>=v and ccc3(255,211,230) or G_ColorWhite)
        end
    end

    return pageLayer
end

function acLmzjTab1:cleanNode()
    if self.selectNode then
        self.selectNode:removeFromParentAndCleanup(true)
        self.selectNode=nil
    end
    if self.gameNode then
        self.gameNode:removeFromParentAndCleanup(true)
        self.gameNode=nil
    end
end

function acLmzjTab1:setCacheData(isClean)
    local saveData = {}
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.lmzj then
            
        end
    end

    if isClean==true then
        self.curChapterId = nil
    else
        local vo = acLmzjVoApi:getAcVo()
        saveData = {
            chapterId=self.selectId,
            chapterCfg=self.chapterData.chapterCfg,
            portTb={},
        }
        for k,v in pairs(self.chapterData.portTb) do
            table.insert(saveData.portTb, {sitNum=v.sitNum, color=v.color, hasShip=v.hasShip, shipType=v.shipType})
        end
        self.curChapterId = chapterId
    end
    socketHelper:lmzj_saveData(saveData, reqCallBack)
    return saveData
end

function acLmzjTab1:getCacheData(callFun)
    local function reqCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            local vo = acLmzjVoApi:getAcVo()
            local cfg = acLmzjVoApi:getCfg()
            -- local cacheStr = sData.data.lmzj.game
            local dataTb = sData.data.game
            callFun(dataTb)
            return
        end
    end
    socketHelper:lmzj_getData(reqCallBack)
end

function acLmzjTab1:getNewCHapterData(selectId)
    local cfg = acLmzjVoApi:getCfg()
    local chapterCfg = G_clone(cfg.chapter[selectId])
    local newData = {
        chapterId=self.selectId,
        chapterCfg=chapterCfg,
        portTb={
            {shipSp = nil, sitTb = {}, sitNum = 0, color = nil, hasShip=false, shipType=nil},
            {shipSp = nil, sitTb = {}, sitNum = 0, color = nil, hasShip=false, shipType=nil},
            {shipSp = nil, sitTb = {}, sitNum = 0, color = nil, hasShip=false, shipType=nil},
            {shipSp = nil, sitTb = {}, sitNum = 0, color = nil, hasShip=false, shipType=nil},
            {shipSp = nil, sitTb = {}, sitNum = 0, color = nil, hasShip=false, shipType=nil},
            {shipSp = nil, sitTb = {}, sitNum = 0, color = nil, hasShip=false, shipType=nil},
        },
    }
    newData = self:randomColor(newData)
    return newData
end

function acLmzjTab1:randomColor(newData)
    local cfg = acLmzjVoApi:getCfg()
    local colorTb=G_shuffleArray({1,2,3,4,5,6,7,8})
    for k,v in pairs(newData.chapterCfg.peopleColorTb) do
        newData.chapterCfg.peopleColorTb[k] = colorTb[v]
    end
    for k,v in pairs(newData.chapterCfg.shipTroops) do
        local shipId = v.id
        local shipColor = cfg.giftlist[shipId].color
        local newColor = colorTb[shipColor]
        local newShipId = (newColor-1)*12+(shipId%12==0 and 12 or shipId%12)
        newData.chapterCfg.shipTroops[k].id = newShipId
    end

    return newData
end

function acLmzjTab1:refreshUi_game(chapterData, callFun)
    local vo = acLmzjVoApi:getAcVo()
    local cfg = acLmzjVoApi:getCfg()
    if chapterData then
        self:cleanNode()
        self.gameNode = CCNode:create()
        self.gameNode:setPosition(0,0)
        self.bgLayer:addChild(self.gameNode)
        self:refreshUi_game2(chapterData)
    else
        self:getCacheData(function(dataTb)
            self:cleanNode()
            self.gameNode = CCNode:create()
            self.gameNode:setPosition(0,0)
            self.bgLayer:addChild(self.gameNode)
            if dataTb and dataTb.chapterId then
                -- local dataTb = G_Json.decode(cacheStr)
                if dataTb.chapterId==self.selectId then

                    local _,cfgTotalNum = acLmzjVoApi:getChapterShipColorTb(self.selectId)
                    local voTotalNum = 0
                    local voNumTb = vo.start and vo.start[2] or {}
                    for k,v in pairs(voNumTb) do
                        voTotalNum = voTotalNum + v
                    end
                    print("cfgTotalNum.....", cfgTotalNum, voTotalNum, self.selectId)
                    if cfgTotalNum~=voTotalNum then
                        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aclmzj_error1", {cfgTotalNum, voTotalNum, self.selectId}),30)
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("aclmzj_error1", {cfgTotalNum, voTotalNum, self.selectId}),nil,self.layerNum+1,nil,function()end)
                        return
                    end

                    for k,v in pairs(dataTb.portTb) do
                        if v.hasShip==true and v.color then
                            local pos = self.portPosTb[k]
                            local shipType = v.shipType
                            local shipPic = "acLmzj_ship"..shipType.."_"..v.color..".png"
                            local shipSp = G_addSp(self.gameNode, pos, shipPic, {anchorCcp = ccp(0.5, 0.5), childNum=self.portChildNum})
                            shipSp:setRotation(25)
                            G_addOneEff(shipSp, G_getC(shipSp), 10, "acLmzj_ship_waveEff", {delay = 0.1, childNum=-1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                            v.shipSp = shipSp

                            v.sitTb = {}
                            local sitNum = v.shipType==1 and 4 or (v.shipType==2 and 6 or 10)
                            for i=1,sitNum do
                                local posTb = self.sitPosTb[shipType][i]
                                local sitSp 
                                if i>v.sitNum then
                                    sitSp = G_addSp(self.gameNode, ccp(posTb.x + (k-1)*50, posTb.y), "acLmzj_shipSit_"..v.color..".png", {anchorCcp = ccp(0.5,0.5), childNum=self.sitChildNum-i, scale=0.6})
                                else
                                    sitSp = G_addSp(self.gameNode, ccp(posTb.x + (k-1)*50, posTb.y), "acLmzj_shipSit_0.png", {anchorCcp = ccp(0.5,0.5), childNum=self.sitChildNum-i, scale=0.6})
                                end
                                table.insert(v.sitTb, sitSp)
                            end
                        end
                    end
                    self:refreshUi_game2(dataTb)
                    if callFun then
                        callFun()
                    end
                    return
                end
            end
            self:refreshUi_game2(dataTb)
        end)
    end
end

function acLmzjTab1:refreshUi_game2(chapterData)
    local vo = acLmzjVoApi:getAcVo()
    local cfg = acLmzjVoApi:getCfg()
    self.chapterData = chapterData
    self.peopleTb = {}
    local barrierCfg = cfg.barrier[self.selectId]
    G_addSp_noPlist(self.gameNode, "public/acLmzj/acLmzjBkg.jpg", ccp(0,G_SH-self.lty), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    G_addLb(self.gameNode, ccp(66, G_SH-152), getlocal("acLmzj_gq_lb", {self.selectId}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(252,255,183)})    
    self.peopleLb = G_addLb(self.gameNode, ccp(55, G_SH-202), #self.chapterData.chapterCfg.peopleColorTb, 20, {anchorCcp=ccp(0,0.5), fColor=ccc3(204,255,248)})    

    -- pro
    local curProNum,maxProNum = self:getCurProNum()    
    local jdBkg = G_addSp(self.gameNode, ccp(0, G_SH-240), "acLmzj_jdBkg.png", {anchorCcp = ccp(0,1)})
    local jw,jh=G_getW(jdBkg),G_getH(jdBkg)
    local ppstr = curProNum<maxProNum and curProNum.."/"..maxProNum or curProNum
    local proStr = getlocal("aclmzj_game_curPro", {ppstr})
    self.proLb = G_addLb(jdBkg, ccp(28, jh-18), proStr, G_getLS(18,14), {anchorCcp=ccp(0,1)})
    AddProgramTimer(jdBkg,ccp(90, 70),11,22,"","acLmzj_proBkg.png","acLmzj_pro.png",33)
    local progress = tolua.cast(jdBkg:getChildByTag(11),"CCProgressTimer")
    progress:setPercentage(curProNum)
    local pw = G_getW(progress)
    self.progress = progress

    local hertNum = 0
    self.proTb={}
    for k,v in pairs(barrierCfg.star) do
        G_addSp(progress, ccp(pw*v, 0), "acLmzj_hert2.png", {anchorCcp = ccp(0.5, 0)})
        local hertSp = G_addSp(progress, ccp(pw*v, 0), "acLmzj_hert1.png", {anchorCcp = ccp(0.5, 0)})
        local hertLb = G_addLb(progress, ccp(pw*v, 0), (v*100).."%", 16, {anchorCcp=ccp(0.5,1)})
        hertSp:setVisible(curProNum>=v*100)
        hertLb:setColor(curProNum>=v*100 and ccc3(255,211,230) or G_ColorWhite)
        table.insert(self.proTb, {hertSp=hertSp, hertLb=hertLb})
        if curProNum>=v*100 then
            hertNum = hertNum + 1
        end
        if k==2 then
            hertLb:setPositionX(G_getPx(hertLb)-2)
        end
    end

    -- rerfect
    local perfectSp = G_addSp(self.gameNode, ccp(0, G_SH-450), "acLmzj_perfect.png", {anchorCcp = ccp(0, 0), childNum = 300, tag=hertNum})
    G_addWrapLb(perfectSp, ccp(G_getW(perfectSp)*0.5, 15), getlocal("acLmzj_btn_perfect"), G_getLS(18,14), 100, {anchorCcp=ccp(0.5,0), lbType="center"})
    local perfectItem = FormatItem((vo.zgFlag~=nil and vo.zgFlag>0) and barrierCfg.vipreward or barrierCfg.reward, true, true)[1]
    G_addItem(perfectSp, self.layerNum, ccp(G_getW(perfectSp)*0.5, 75), 60, perfectItem, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})

    -- people
    for i=1,13 do
        local colorId = self.chapterData.chapterCfg.peopleColorTb[i]
        if colorId~=nil then
            local peopic = "acLmzj_people"..colorId..colorId..".png"
            if i==1 or i==2 or i==12 or i==13 then
                peopic = "acLmzj_people"..colorId..".png"
            end
            local psp = G_addSp(self.gameNode, ccp(self.peoplePosTb[i].x, self.peoplePosTb[i].y), peopic, {anchorCcp = ccp(0.5, 0.5), childNum=self.peopleChildNum-i})
            table.insert(self.peopleTb, {
                psp = psp,
                color = colorId,
            })
        end
    end
    G_addSp(self.gameNode, ccp(G_SW, G_SH-245), "acLmzj_lg.png", {anchorCcp = ccp(1,0)})
    -- port
    local freeNum,buyNextNeedGold = acLmzjVoApi:getFreePortNumByChapter(self.selectId)
    self.portLockSpTb = {}
    for i=1,6 do
        local sitInfo = self.chapterData.portTb[i]
        local pos = ccp(self.portPosTb[i].x, self.portPosTb[i].y)
        G_addSp(self.gameNode, pos, "acLmzj_shipSit.png", {anchorCcp = ccp(0.5, 0.5)})            
        if i>freeNum then
           local lockSp = G_addSp(self.gameNode, pos, "acLmzj_ship_lock.png", {anchorCcp = ccp(0.5, 0.5),layerNum=self.layerNum,touchNum=5,callFun=function()
                    local freeNum,buyNextNeedGold = acLmzjVoApi:getFreePortNumByChapter(self.selectId)
                    local function reqCallBack(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.lmzj then
                            acLmzjVoApi:updateData(sData.data.lmzj)
                            table.remove(self.portLockSpTb, 1, 1):removeFromParentAndCleanup(true)
                            playerVoApi:setGems(playerVoApi:getGems()-buyNextNeedGold)
                        end
                    end
                    local function callBack()
                        socketHelper:lmzj_buyslot(self.selectId, reqCallBack)
                    end
                    G_checkGem(buyNextNeedGold,getlocal("acLmzj_game_unlock_port",{buyNextNeedGold}),self.layerNum,callBack)
            end})
            table.insert(self.portLockSpTb, lockSp)

        end
    end

    -- ship
    self.allShipTb = {}
    local shipTb = self.chapterData.chapterCfg.shipTroops
    for k,v in pairs(shipTb) do
        local shipCfg = cfg.giftlist[v.id]
        v.color = v.color or shipCfg.color
        local shipPic = "acLmzj_ship"..shipCfg.type.."_"..(v.color or shipCfg.color)..".png"
        local py = v.pos[2] + (G_SH-1136)
        local shipSp = G_addSp(self.gameNode, ccp(v.pos[1], py), shipPic, {anchorCcp = ccp(0.5, 0.5), scale=0.7})
        shipSp:setRotation(shipCfg.rotation)
        G_addSp(shipSp, ccp(G_getW(shipSp)*0.5, G_getH(shipSp)), "acLmzj_ship_arrow.png", {anchorCcp = ccp(0.5, 1)})
        -- G_addSp(shipSp, G_getC(shipSp), "acLmzj_test"..shipCfg.type..".png", {anchorCcp = ccp(0.5, 0.5), opacity=200, childNum=-1})
        local sw,sh=G_getW(shipSp),G_getH(shipSp)
        -- local newRect = {
        --         {v.pos[1] - sw*0.5 + shipCfg.rect[1][1], py - sh*0.5 + shipCfg.rect[1][2]},
        --         {v.pos[1] - sw*0.5 + shipCfg.rect[2][1], py - sh*0.5 + shipCfg.rect[2][2]},
        --         {v.pos[1] - sw*0.5 + shipCfg.rect[3][1], py - sh*0.5 + shipCfg.rect[3][2]},
        --         {v.pos[1] - sw*0.5 + shipCfg.rect[4][1], py - sh*0.5 + shipCfg.rect[4][2]},
        --     }
        local bw,bh=G_getW(shipSp)*0.5*0.7,G_getH(shipSp)*0.5*0.7
        local px,py=v.pos[1],py
        local newRect = {
            {px-bw, py+bh}, {px+bw, py+bh}, {px+bw, py-bh}, {px-bw, py-bh}
        }

        local x1,y1 = G_rotate_point(px,py,newRect[1][1], newRect[1][2], shipCfg.rotation)
        local x2,y2 = G_rotate_point(px,py,newRect[2][1], newRect[2][2], shipCfg.rotation)
        local x3,y3 = G_rotate_point(px,py,newRect[3][1], newRect[3][2], shipCfg.rotation)
        local x4,y4 = G_rotate_point(px,py,newRect[4][1], newRect[4][2], shipCfg.rotation)
        local newRect
        if shipCfg.rotation==52 then
            newRect = {
                {math.ceil(x1),math.ceil(y1)}, {math.ceil(x2),math.ceil(y2)}, {math.ceil(x3),math.ceil(y3)}, {math.ceil(x4),math.ceil(y4)}
            }
        elseif shipCfg.rotation==128 then
            newRect = {
                {math.ceil(x4),math.ceil(y4)}, {math.ceil(x1),math.ceil(y1)}, {math.ceil(x2),math.ceil(y2)}, {math.ceil(x3),math.ceil(y3)}
            }
        elseif shipCfg.rotation==232 then
            newRect = {
                {math.ceil(x3),math.ceil(y3)}, {math.ceil(x4),math.ceil(y4)}, {math.ceil(x1),math.ceil(y1)}, {math.ceil(x2),math.ceil(y2)}
            }
        elseif shipCfg.rotation==308 then
            newRect = {
                {math.ceil(x2),math.ceil(y2)}, {math.ceil(x3),math.ceil(y3)}, {math.ceil(x4),math.ceil(y4)}, {math.ceil(x1),math.ceil(y1)}
            }
        end

        shipSp.shipId = v.id
        table.insert(self.allShipTb, {shipSp=shipSp, rect=newRect, pos=ccp(G_getPx(shipSp), G_getPy(shipSp))})

        -- test
        -- G_addSp(self.gameNode, ccp(newRect[1][1], newRect[1][2]), "item_prop_7624.png", {anchorCcp = ccp(0.5, 0.5), scale=0.1, childNum=100})
        -- G_addSp(self.gameNode, ccp(newRect[2][1], newRect[2][2]), "item_prop_7624.png", {anchorCcp = ccp(0.5, 0.5), scale=0.1, childNum=100})
        -- G_addSp(self.gameNode, ccp(newRect[3][1], newRect[3][2]), "item_prop_7624.png", {anchorCcp = ccp(0.5, 0.5), scale=0.1, childNum=100})
        -- G_addSp(self.gameNode, ccp(newRect[4][1], newRect[4][2]), "item_prop_7624.png", {anchorCcp = ccp(0.5, 0.5), scale=0.1, childNum=100})

        -- G_addLb(shipSp, G_getC(shipSp), k, 25,{anchorCcp = ccp(0.5, 0.5),childNum=5,fColor=G_ColorWhite})
    end

    -- rewardBtn
    local function shoRewardFun()
        G_showReward5(self.layerNum+1, CCSizeMake(540, 500), getlocal("aclmzj_game_reward_desc"),cfg.randshow,getlocal("ac_jjhd_award"), 4, {showProNum=true})
    end
    G_addBtn(self.gameNode, self.layerNum, ccp(G_SW-10, G_SH-288), "", "ac_Lmzj_rewardBtn.png", "ac_Lmzj_rewardBtn.png", shoRewardFun, {anchorCcp=ccp(1,1)})

    local btnY = G_SH-900
    local btnLbY = G_getLS(30, 18)
    -- taskBtn
    local function showTaskFun()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acLmzjTaskDialog"
        local openDialog=acLmzjTaskDialog:new(function()
            self:refreshUi_game()
        end)
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(768, 800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("task"),true,self.layerNum+1);
        sceneGame:addChild(vd,self.layerNum+1)
    end
    local taskBtn = G_addBtn(self.gameNode, self.layerNum, ccp(10, btnY), "", "acLmzj_task.png", "acLmzj_task.png", showTaskFun, {anchorCcp=ccp(0,0.5)})

    if acLmzjVoApi:canReward() then
        G_addSp(taskBtn, ccp(taskBtn:getContentSize().width - 15, taskBtn:getContentSize().height - 15), "newNumBg.png",{scale=1, tag = 101})
    end

    -- resetBtn
    local function showResetFun()
        local function resetFun()
            if G_checkClickEnable()==false then
                do return end
            end
            -- self:setCacheData(true)

            local newData = acLmzjTab1:getNewCHapterData(self.selectId)
            local function reqCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.lmzj then
                    acLmzjVoApi:updateData(sData.data.lmzj)
                    self:updateChapterData()
                    self:refreshUi_game(newData)
                end
            end
            

            local shipTroops = newData.chapterCfg.shipTroops
            -- 1红 2绿 3深蓝 4黄 5紫  6浅蓝 7橘黄 8粉
            local colorTb = {0,0,0,0,0,0,0,0}
            for k,v in pairs(shipTroops) do
                local color = cfg.giftlist[v.id].color
                colorTb[color] = colorTb[color] + 1
            end

            socketHelper:lmzj_start(self.selectId, colorTb, reqCallBack)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),resetFun,getlocal("dialog_title_prompt"),getlocal("acLmzj_game_reset_tips"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        do return end
    end
    G_addBtn(self.gameNode, self.layerNum, ccp(G_SW-10, btnY), "", "acLmzj_btn_reset.png", "acLmzj_btn_reset.png", showResetFun, {anchorCcp=ccp(1,0.5)})

    local itemNumLb1,itemNumLb2,itemNumLb3
    local lastNum1 = acLmzjVoApi:getItemBuyNum(1)
    local lastNum2 = acLmzjVoApi:getItemBuyNum(2)
    local lastNum3 = acLmzjVoApi:getItemBuyNum(3)
    local function buyItemFun(idx)
        vo.getWayItemIdx = idx
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
        wayTb = cfg["getway"..idx]
        local td = acFhjtbGetDiceSD:new()
        local function closeCallBack()
            local vo = acLmzjVoApi:getAcVo()
            itemNumLb1:setString(vo.a1)
            itemNumLb2:setString(vo.a2)
            itemNumLb3:setString(vo.a3)
        end
        local params = {closeCallBack = closeCallBack,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, dataTb={acType="lmzj", wayTb=wayTb, noTouch=true}}
        td:init(params)
    end

    local function useItemFun(idx)
        local function reqCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.lmzj then
                acLmzjVoApi:updateData(sData.data.lmzj)
                local vo = acLmzjVoApi:getAcVo()
                if idx==1 then
                    itemNumLb1:setString(vo.a1)
                    self:useItem_refresh()
                elseif idx==2 then
                    itemNumLb2:setString(vo.a2)
                    self:useItem_remove()
                elseif idx==3 then
                    itemNumLb3:setString(vo.a3)
                    self:useItem_change()
                end
            end
        end
        local function useFun()
            socketHelper:lmzj_use(idx, reqCallBack)
        end
        local function askFun()
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),useFun,getlocal("dialog_title_prompt"),getlocal("aclmzj_game_use_item", {buyNextNeedGold}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
        if idx==2 then
            for k,v in pairs(self.chapterData.portTb) do
                if v.hasShip==true then
                    askFun()
                    return
                end
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aclmzj_useItem_remove_tips"),30)
            return
        else
            askFun()
        end
        
    end

    -- refreshBtn
    local function showRefreshFun()
        if vo.a1<1 then
            buyItemFun(1)
            return
        end
        useItemFun(1)
    end
    local refreshBtn = G_addBtn(self.gameNode, self.layerNum, ccp(G_SW*0.5-136, btnY), getlocal("acLmzj_btn_refresh"), "acLmzj_btn_refresh.png", "acLmzj_btn_refresh.png", showRefreshFun, {anchorCcp=ccp(0.5,0.5), lbTag=11})
    local lb = tolua.cast(refreshBtn:getChildByTag(11),"CCLabelTTF")
    lb:setPositionY(btnLbY)
    lb:setFontSize(G_getLS(20,18))
    lb:setColor(ccc3(255,242,239))
    G_addSp(refreshBtn, ccp(0,0), "acLmzj_blackBkg.png", {anchorCcp=ccp(0,0), childNum=1, opacity=G_getLS(0, 255)})

    itemNumLb1 = G_addLb(refreshBtn, ccp(G_getW(refreshBtn)*0.5, G_getH(refreshBtn)), vo.a1, 20,{anchorCcp = ccp(0.5, 0),childNum=5,fColor=ccc3(255,232,175)})

    -- removeBtn
    local function showRemoveFun()
        if vo.a2<1 then
            buyItemFun(2)
            return
        end
        useItemFun(2)
    end
    local removeBtn = G_addBtn(self.gameNode, self.layerNum, ccp(G_SW*0.5, btnY), getlocal("acLmzj_btn_remove"), "acLmzj_btn_remove.png", "acLmzj_btn_remove.png", showRemoveFun, {anchorCcp=ccp(0.5,0.5), lbTag=11})
    local lb = tolua.cast(removeBtn:getChildByTag(11),"CCLabelTTF")
    lb:setPositionY(btnLbY)
    lb:setFontSize(G_getLS(20,18))
    lb:setColor(ccc3(255,242,239))
    G_addSp(removeBtn, ccp(0,0), "acLmzj_blackBkg.png", {anchorCcp=ccp(0,0), childNum=1, opacity=G_getLS(0, 255)})

    itemNumLb2 = G_addLb(removeBtn, ccp(G_getW(removeBtn)*0.5, G_getH(removeBtn)), vo.a2, 20,{anchorCcp = ccp(0.5, 0),childNum=5,fColor=ccc3(255,232,175)})

    -- changeBtn
    local function showChangeFun()
        if vo.a3<1 then
            buyItemFun(3)
            return
        end
        useItemFun(3)
    end
    local changeBtn = G_addBtn(self.gameNode, self.layerNum, ccp(G_SW*0.5+136, btnY), getlocal("acLmzj_btn_change"), "acLmzj_btn_change.png", "acLmzj_btn_change.png", showChangeFun, {anchorCcp=ccp(0.5,0.5), lbTag=11})
    local lb = tolua.cast(changeBtn:getChildByTag(11),"CCLabelTTF")
    lb:setPositionY(btnLbY)
    lb:setFontSize(G_getLS(20,18))
    lb:setColor(ccc3(255,242,239))
    G_addSp(changeBtn, ccp(0,0), "acLmzj_blackBkg.png", {anchorCcp=ccp(0,0), childNum=1, opacity=G_getLS(0, 255)})

    itemNumLb3 = G_addLb(changeBtn, ccp(G_getW(changeBtn)*0.5, G_getH(changeBtn)), vo.a3, 20,{anchorCcp = ccp(0.5, 0),childNum=5,fColor=ccc3(255,232,175)})

    self:updateProUi()
    self:FindShipByPeople()
end

function acLmzjTab1:useItem_refresh()
    local function useFun()
        self:showTouchMask()
        local vo = acLmzjVoApi:getAcVo()
        local cfg = acLmzjVoApi:getCfg()

        local shipTb = self.chapterData.chapterCfg.shipTroops
        local colorTb = {}
        -- 将所有船按船类型（大小）分类，存下他们的颜色
        for k,v in pairs(shipTb) do
            local shipCfg = cfg.giftlist[v.id]
            if colorTb[shipCfg.type]==nil then
                colorTb[shipCfg.type] = {}
            end
            table.insert(colorTb[shipCfg.type], v.color or shipCfg.color)
        end

        -- 然后将颜色打乱
        for k,v in pairs(colorTb) do
            v = G_shuffleArray(v)
        end

        -- 重新分配给船
        for k,v in pairs(shipTb) do
            local shipCfg = cfg.giftlist[v.id]
            v.color = table.remove(colorTb[shipCfg.type], 1, 1)
        end

        self:setCacheData()
        self:refreshUi_game(nil, function()
            for k,v in pairs(self.allShipTb) do
                v.shipSp:setScale(0)
                E_scaleTo(v.shipSp, 0.7, 0.2, function()
                    if k>=#self.allShipTb then
                        self:hideTouchMask()
                        self:FindShipByPeople()
                    end
                end)
            end
        end)
    end
    useFun()
    
end

function acLmzjTab1:showTouchMask2()
    if self.touchMask2 then
        self.touchMask2:setPositionX(0)
    end
end

function acLmzjTab1:hideTouchMask2()
    if self.touchMask2 then
        self.touchMask2:setPositionX(9999)
    end
end

function acLmzjTab1:useItem_remove()
    local peopleIdx = 1
    local function findShip()
        self:showTouchMask2()
        local portHasShip = false
        local color = self.chapterData.chapterCfg.peopleColorTb[peopleIdx]
        for k,v in pairs(self.chapterData.portTb) do
            if v.hasShip==true then
                portHasShip = true
            end
            if v.color == color and v.hasShip==true then
                print("找到船：", peopleIdx)
                -- 找到船，人上船
                table.remove(self.chapterData.chapterCfg.peopleColorTb, peopleIdx, 1)
                self.peopleLb:setString(#self.chapterData.chapterCfg.peopleColorTb)
                local pInfo
                if peopleIdx>13 then
                    local psp = G_addSp(self.gameNode, ccp(self.peoplePosTb[13].x, self.peoplePosTb[13].y+50), "acLmzj_people"..color..".png", {anchorCcp = ccp(0.5, 0.5)})
                    pInfo = {psp = psp}
                else
                    pInfo = table.remove(self.peopleTb, peopleIdx, 1)
                end
                self:movePeople(pInfo, k)
                E_dealyFun(self.gameNode, self.speed_move_people, function()
                    print("人上船后后面人移动补齐")
                    self:moveAllPeople(function()
                        print("所有人补齐后，下一个人上船")
                        findShip()
                    end)
                    -- E_dealyFun(self.gameNode, self.speed_move_people+0.05, function()
                    --     print("所有人补齐后，下一个人上船")
                    --     findShip()
                    -- end)
                end)
                
                return
            end
        end
        if portHasShip==true then
            peopleIdx = peopleIdx + 1
            print("没找到，开始找下一个", peopleIdx-1)
            findShip()
        else
            print("船都走光了")
            local waitTime = self.speed_move_people + 0.1 + self.speed_move_ship * 4 --这个时间是人上船然后，船满离开的时间，防止这期间做了什么操作引起问题
            E_dealyFun(self.gameNode, waitTime, function()
                self:hideTouchMask2()
            end)
        end
    end
    findShip()
end

function acLmzjTab1:useItem_change()
    self:showTouchMask()
    local vo = acLmzjVoApi:getAcVo()
    local cfg = acLmzjVoApi:getCfg()

    -- 将颜色打乱
    self.chapterData.chapterCfg.peopleColorTb = G_shuffleArray(self.chapterData.chapterCfg.peopleColorTb)
    
    self:setCacheData()
    self:refreshUi_game(nil, function()
        for k,v in pairs(self.peopleTb) do
            v.psp:setScale(0)
            E_scaleTo(v.psp, 1, 0.2, function()
                if k>=#self.peopleTb then
                    self:hideTouchMask()
                end
            end)
        end
    end)
end

function acLmzjTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

end

function acLmzjTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
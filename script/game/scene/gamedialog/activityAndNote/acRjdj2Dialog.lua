acRjdj2Dialog=commonDialog:new()

function acRjdj2Dialog:new(closeCallFunc)
    local nc={}
    setmetatable(nc, self)
    nc.closeCallFunc = closeCallFunc

    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acRjdj/acRjdj")
    G_ap("public/acRjdj/acRjdj2")
    G_ap("public/acFqzz/acFqzzImage")

    return nc
end 

function acRjdj2Dialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.rjdj2 then
            acRjdj2VoApi:updateData(sData.data.rjdj2)
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:rjdj2_refresh(realSwitchSubTab)
end

function acRjdj2Dialog:initTitle()

    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    if self:checkCanRefresh() == false then
        do return end
    end

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acRjdj2VoApi:getAcVo()

    -- banner 时间 info
    local banner = G_addSp_noPlist(self.bgLayer, "public/acRjdj/ac_rjdj2_banner.jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1})

    local timeStr1 = acRjdj2VoApi:getTimeStr()
    local timeLabel1 = G_addLb(banner, ccp(G_SW/2, G_getH(banner) - 25), getlocal("activity_timeLabel")..": "..timeStr1, 20, {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=ccc3(254, 246, 206)})

    local infoLable = "ac_rjdj2_info"
    local infoParamTb = {{vo.acCfg.taskList[vo.d].value1},{nil},{nil},{nil},{nil}}
    G_addInfoBtn(banner, self.layerNum, ccp(G_SW - 30, G_getH(banner) - 25), 5, infoLable,{touchNum=5, scale=1,paramTb=infoParamTb,anchorCcp=ccp(0.5,0.5)})
    self:initFlexibleUI()
end

function acRjdj2Dialog:initFlexibleUI()
    local vo=acRjdj2VoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        do return end
    end
    local boxState = vo.boxState--1未完成 2已完成未领取 3已领取
    local taskAll = vo.acCfg.taskList
    local acH = G_SH-80 --界面高度
    local curBox = vo.d--当前展示第x个宝箱的内容
    local maxDay = #taskAll

    -- 当天的领完了
    if boxState[vo.d] == "3" then
        curBox = math.min(vo.d+1, maxDay) 
    end

    local curReward = FormatItem(vo.acCfg.taskList[curBox].r,nil,true)
    local itemW = 80
    local itemSpace = 10
    --local boxRank = {"1st","2nd","3rd","4th","5th"}

    local boxDesc
    local boxDescColor = G_ColorWhite
    if boxState[vo.d] == "3" then
        if vo.d == maxDay then -- 最后一天
            boxDesc = getlocal("ac_rjdj2_lbAllGet")
            boxDescColor = ccc3(227, 139, 105)
        else
            boxDesc = getlocal("ac_rjdj2_lbGetTomorrow")
            boxDescColor = G_ColorGreenNew
        end
    else
        boxDesc = getlocal("ac_rjdj_lb3",{curBox})
    end

    self.UIBkg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW,acH), {anchorCcp=ccp(0, 0), childNum=3, opacity=0})

    -- 奖励展示
    local rewardBg = G_addSp_noPlist(self.UIBkg, "public/acRjdj/ac_rjdj2_itemBg.png", ccp(G_SW/2, acH - 250), {anchorCcp=ccp(0.5, 1), childNum=5})
    local topDesc = G_addWrapLb(rewardBg, ccp(G_getW(rewardBg)/2,G_getH(rewardBg) - 10), getlocal("ac_rjdj2_lbtaskDesc",{vo.acCfg.taskList[vo.d].value1}), G_getLS(20,16), G_SW - 50, {anchorCcp=ccp(0.5,1), lbType="center", fColor=ccc3(243, 209, 92)})
    local line = G_addSp(rewardBg, ccp(topDesc:getPositionX(), topDesc:getPositionY()-G_getH(topDesc)-5), "ac_rjdj2_line.png", {anchorCcp=ccp(0.5,0.5)})
    local getRLb = G_addLb(rewardBg, ccp(topDesc:getPositionX(), line:getPositionY()-5), boxDesc, G_getLS(20,16), {anchorCcp = ccp(0.5,1), fColor=boxDescColor})

    local itemCount = SizeOfTable(curReward)
    local beginX = (G_getW(rewardBg) - itemCount*itemW - (itemCount-1)*itemSpace)/2
    local iconY = getRLb:getPositionY() - G_getH(getRLb) - 5 - itemW/2
    for k, v in pairs(curReward) do
        local rewardItem = G_addItem(rewardBg, self.layerNum, ccp( beginX + (k - 1) * (itemW + itemSpace), iconY), itemW, v, {anchorCcp = ccp(0, 0.5),isHideHasNum = true,isShowNum = true,touchNum = 1})
        if v.type=="p" then
            G_showPropDetail2(v.key,rewardItem,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-2)
        end
    end
    G_addLb(rewardBg, ccp(G_SW-30,G_getH(rewardBg)+5), getlocal("ac_rjdj2_lbVipPointGet",{vo.points}), G_getLS(20,16), {anchorCcp = ccp(1,0), fColor=G_orangeBtnColor})
    
    -- 宝箱底图
    local boxBg=CCSprite:create("public/acRjdj/ac_rjdj2_bg.png")
    boxBg:setAnchorPoint(ccp(0.5, 0))
    boxBg:setPosition(G_SW/2, 0)
    self.UIBkg:addChild(boxBg,1)
    if G_isIPad(1,2) == 1 then
        boxBg:setPosition(G_SW/2, -160)
    end

    --充值按钮
    local rechargeBtnLb = getlocal("ac_jhxg_tab1_btn2")
    local rechargeEnable = true
    if boxState[curBox] == "2" then
        rechargeBtnLb = getlocal("daily_scene_get")
    elseif boxState[curBox] == "3" then
        rechargeBtnLb = getlocal("activity_hadReward")
        rechargeEnable = false
    end
    local function goToCharge()
        if boxState[curBox] == "1" then
            vipVoApi:showRechargeDialog(self.layerNum+1)
            self:close()
        elseif boxState[curBox] == "2" then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.rjdj2 then
                    acRjdj2VoApi:updateData(sData.data.rjdj2) 
                    FormatItem2(sData.data.rjdj2.reward, true, true)
                    G_dadian2("ac_rjdj_boxReward_"..curBox,1)
                    self:updateUI()
                end
            end
            socketHelper:rjdj2_task(curBox,realSwitchSubTab)
        end
    end
    G_addBtn(rewardBg, self.layerNum, ccp(G_getW(rewardBg)/2, iconY-itemW/2-10), rechargeBtnLb, "BtnRecharge.png", "BtnRecharge_Down.png", goToCharge, {anchorCcp=ccp(0.5, 1),scale=0.9,enabled=rechargeEnable}) 

    --五个宝箱
    local sy = 0
    if G_isIPad(1,2) == 1 then
        sy = -160
    end
    local boxPos = { -- 宝箱坐标
        ccp(123.5, 249+sy),
        ccp(521.5, 249+sy),
        ccp(476.5, 459+sy),
        ccp(179.5, 459+sy),
        ccp(321.5, 398+sy)
    }

    local seatPos = { -- 宝箱底座的坐标
        ccp(123.5, 194+sy),
        ccp(520.5, 194+sy),
        ccp(478.5, 422+sy),
        ccp(182.5, 422+sy),
        ccp(321.5, 315+sy)
    }

    local seatType = {2, 2, 3, 3, 1}
    local boxScale = {0.65, 0.65, 0.45, 0.45, 1.0}
    local numBgScale = {0.7, 0.7, 0.55, 0.55, 1}
    local numBgY = {35, 35, 27, 27, 60}

    for k, v in pairs(boxState) do
        local boxCommonPic = "ac_rjdj2_boxYellow.png"
        local boxOpenPic = "ac_rjdj2_boxYellowOpen.png"

        if k == maxDay then
            boxCommonPic = "ac_rjdj2_boxRed.png"
            boxOpenPic = "ac_rjdj2_boxRedOpen.png"
        end

        local boxPic = boxCommonPic
        if v == "3" then
            boxPic = boxOpenPic
        end

        local function boxButtonFunc(tag, object)
            local btnStr
            if v == "1" then
                btnStr = getlocal("confirm")
            elseif v == "2" then
                btnStr = getlocal("daily_scene_get")
            elseif v == "3" then
                btnStr = getlocal("activity_hadReward")
            end

            local function btnCallFunc()
                if v == "2" then
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.rjdj2 then
                            acRjdj2VoApi:updateData(sData.data.rjdj2) 
                            FormatItem2(sData.data.rjdj2.reward, true, true)
                            G_dadian2("ac_rjdj2_boxReward_"..tag,1)
                            if G_checkCanRrefreshAfterRequest(self) == true then
                                self:updateUI()
                            end
                        end
                    end
                    socketHelper:rjdj2_task(tag,realSwitchSubTab)
                end
            end
            local btnEnabled = true
            if v == "3" then
                btnEnabled = false
            end
            local rCfg = vo.acCfg.taskList[tag].r
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), btnStr, btnCallFunc,{},{rCfg}, getlocal("ac_rjdj_lb5",{tag}), nil, btnEnabled)
        end

        local boxSeat = G_addSp(self.UIBkg, seatPos[k], "ac_rjdj2_boxSeat"..seatType[k]..".png", {anchorCcp=ccp(0.5,0.5), childNum=5})
        local boxBtn = G_addBtn(self.UIBkg, self.layerNum, boxPos[k], nil, boxPic, boxPic, boxButtonFunc, {anchorCcp=ccp(0.5,0.5),childNum = 7,scale=boxScale[k], tag=k}) 
        if v == "2" then -- 可领取的状态
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            lightSp:setAnchorPoint(ccp(0.5,0.5))
            lightSp:setPosition(boxPos[k])
            self.UIBkg:addChild(lightSp, 6)
            lightSp:setScale(boxScale[k]*1.1)
            local acRotate = CCRotateBy:create(1,90)
            local acForever = CCRepeatForever:create(acRotate)
            lightSp:runAction(acForever)
        end

        if v ~= "3" then
            local effIndex = 1
            local effPos = ccp(G_getW(boxSeat)/2, 20)
            local effBaseScale = 2.5
            if k == maxDay then
                effIndex = 2
                effPos = ccp(G_getW(boxSeat)/2, 40)
            end
            local boxDiEff = G_addSp(boxSeat,effPos,"ac_fqzz_diEff"..effIndex.."_0.png",{anchorCcp=ccp(0.5,0),childNum=1})
            local boxDiAnim = G_getImageSequenceAnimate("ac_fqzz_diEff"..effIndex.."_",0,9,0.1,true)
            boxDiEff:runAction(boxDiAnim)
            boxDiEff:setScale(boxScale[k]*effBaseScale)
        end

        -- 第几天的标志
        local dayBg = G_addSp(boxSeat, ccp(G_getW(boxSeat)/2, numBgY[k]), "ac_rjdj2_dayNumBg.png", {anchorCcp=ccp(0.5,0.5), childNum=5, scale=numBgScale[k]})
        local dayLb = G_addLb(dayBg, ccp(G_getW(dayBg)/2, G_getH(dayBg)/2), k, 20, {anchorCcp=ccp(0.5, 0.5), childNum=1})
        dayLb:setScale(1/numBgScale[k])
    end

end

function acRjdj2Dialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    if self:checkCanRefresh() == false then
        do return end
    end
    
    local vo = acRjdj2VoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self:checkCanRefresh() == true then
                --在此刷新
                if self.UIBkg and tolua.cast(self.UIBkg, "LuaCCScale9Sprite") then
                    self.UIBkg:removeFromParentAndCleanup(true)
                    self:initFlexibleUI()
                end
            end
        end
    end
end

function acRjdj2Dialog:dispose()
    if self.closeCallFunc then
        self.closeCallFunc()
    end

    if self.UIBkg then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg=nil
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil


    spriteController:removeTexture("public/acRjdj/ac_rjdj2_bg.png")

    G_rj("public/acRjdj/ac_rjdj2_banner.jpg")
    G_rj("public/acRjdj/ac_rjdj2_itemBg.png")
    G_rp("public/acRjdj/acRjdj")
    G_rp("public/acRjdj/acRjdj2")
    G_rp("public/acFqzz/acFqzzImage")
end

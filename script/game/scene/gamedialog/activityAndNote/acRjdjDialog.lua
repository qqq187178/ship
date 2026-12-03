acRjdjDialog=commonDialog:new()

function acRjdjDialog:new(closeCallFunc)
    local nc={}
    setmetatable(nc, self)
    nc.closeCallFunc = closeCallFunc

    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    spriteController:addPlist("public/acRjdj/acRjdj.plist")
    spriteController:addTexture("public/acRjdj/acRjdj.pvr.ccz")

    return nc
end 

function acRjdjDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.verStr = ""
    self.showVer = 1
    local acVo = acRjdjVoApi:getAcVo()
    if acVo and acVo.appear > 1 then
        self.verStr = "_v"..acVo.appear
        self.showVer = acVo.appear
    end

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.rjdj then
            acRjdjVoApi:updateData(sData.data.rjdj)
            if self.showVer == 2 then
                self:initTitle2()
            else
                self:initTitle()
            end
            self:updateUI()
        end
    end
    socketHelper:rjdj_refresh(realSwitchSubTab)
end

function acRjdjDialog:initTitle2()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    local vo=acRjdjVoApi:getAcVo()

    -- 底图
    local botBg = G_addSp_noPlist(self.bgLayer, "public/acRjdj/ac_rjdj_mainBg"..self.verStr..".jpg", ccp(G_SW/2, G_SH - 80), {anchorCcp=ccp(0.5, 1), childNum=1})

    local curBox = acRjdjVoApi:getCurDay()--当前展示第x个宝箱的内容
    local infoLable = "ac_rjdj_info"
    local infoParamTb = {{vo.acCfg.taskList[curBox].value1},{nil},{nil},{nil},{nil}}
    local timeLb1,timeLb2 = G_addAcTime(botBg, vo.st, vo.acEt, ccp(G_SW/2, G_getH(botBg) - 15), {anchorCcp=ccp(0.5,0.5), type=1, fsize=20})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(botBg, self.layerNum, ccp(G_SW - 30, G_getH(botBg) - 35), 5, infoLable,{touchNum=5, scale=1,paramTb=infoParamTb,anchorCcp=ccp(0.5,0.5),strKeyTb={"ac_rjdj_info1_v2",nil,"ac_rjdj_info3_v2"}})

    -- 充值奖励展示
    self:initFlexibleUI()
end

function acRjdjDialog:initTitle()

    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    local vo=acRjdjVoApi:getAcVo()
    local curBox = acRjdjVoApi:getCurDay()--当前展示第x个宝箱的内容

    -- info  活动Banner 时间和弹出信息
    local banner = LuaCCScale9Sprite:createWithSpriteFrameName("ac_rjdj_banner.png",CCRect(1, 337, 1, 1),function()end)
    banner:setContentSize(CCSizeMake(G_SW, G_SH/2))
    banner:setAnchorPoint(ccp(0.5,1))
    banner:setPosition(ccp(G_SW/2,G_SH-80))
    self.bgLayer:addChild(banner,2)


    local infoLable = "ac_rjdj_info"
    local infoParamTb = {{vo.acCfg.taskList[curBox].value1},{nil},{nil},{nil},{nil}}
    local timeLb1,timeLb2 = G_addAcTime(banner, vo.st, vo.acEt, ccp(G_SW/2, G_getH(banner) - 15), {anchorCcp=ccp(0.5,0.5), type=1, fsize=20})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(banner, self.layerNum, ccp(G_SW - 30, G_getH(banner) - 25), 5, infoLable,{touchNum=5, scale=1,paramTb=infoParamTb,anchorCcp=ccp(0.5,0.5)})

    G_addScale9Sp(self.bgLayer, ccp(0, 0), "ac_rjdj_fill.png", CCRect(10,8,1,1), CCSizeMake(G_SW, G_SH/2) ,{childNum = 1})
    self:initFlexibleUI()
end

function acRjdjDialog:initFlexibleUI()
    if self.UIBkg and G_isNull(self.UIBkg) == false then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    local vo=acRjdjVoApi:getAcVo()
    local taskList = vo.acCfg.taskList

    local acH = G_SH-80 --界面高度
    local curBox = acRjdjVoApi:getCurDay()--当前展示第x个宝箱的内容
    local curReward = FormatItem(taskList[curBox].r,nil,true)
    local itemW = 80
    local itemSpace = 10
    local boxState = vo.boxState--1未完成 2已完成未领取 3已领取
    local boxPos = {ccp(154,acH - G_is5x(910,810)),ccp(193,acH - G_is5x(790,690)),ccp(446,acH - G_is5x(810,710)),ccp(497,acH - G_is5x(922,822)),ccp(G_SW/2,acH - G_is5x(860,760))}--宝箱坐标
    local boxScale = {0.85,0.75,0.75,0.85,1}
    local boxDesc,boxDescColor
    if boxState[curBox] == "3" then
        boxDesc = getlocal("ac_rjdj_lb4",{curBox})
        boxDescColor = G_PropertyColor18
    else
        boxDesc = getlocal("ac_rjdj_lb3",{curBox})
        boxDescColor = G_attributeColor
    end

    self.UIBkg = CCNode:create()
    --self.UIBkg:setContentSize(CCSizeMake(G_SW,acH))
    self.UIBkg:setAnchorPoint(ccp(1,1))
    --self.UIBkg:setPosition(G_SW,acH)
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,3)

    --展示今日的奖励
    local rBgY = acH - 257
    if self.showVer == 2 then
        rBgY = acH - 55
    end
    local rewardBg = G_addSp(self.UIBkg, ccp(G_SW/2, rBgY), "ac_rjdj_itemBg"..self.verStr..".png", {anchorCcp=ccp(0.5,1),childNum=5})

    local itemNodeY = 105
    local lb1Y, lb1Color = G_getH(rewardBg) - 10, G_orangeBtnColor
    local lb2Sr = getlocal("ac_rjdj_lb2",{vo.gems})
    local lb2Color = G_orangeBtnColor
    local btnY = 15
    if self.showVer == 2 then
        itemNodeY = 133
        lb1Y,lb1Color = G_getH(rewardBg) - 23, G_ColorWhite
        lb2Color = ccc3(227, 139, 105)
        btnY = 50

        boxPos = {ccp(430,acH - 495),ccp(170, acH-590),ccp(403,acH - 755)}--宝箱坐标
        boxScale = {1,1,1}
    end

    if self.showVer == 1 then
        local boxBg=CCSprite:create("public/acRjdj/ac_rjdj_bg.jpg")
        boxBg:setAnchorPoint(ccp(0.5,1))
        boxBg:setPosition(G_SW/2,acH - 257 - G_getH(rewardBg) + G_is5x(30,130))
        self.UIBkg:addChild(boxBg,1)
    end

    local itemNode = CCNode:create()
    itemNode:setContentSize(CCSizeMake(itemW * #curReward + itemSpace * (#curReward - 1),itemW))
    itemNode:setAnchorPoint(ccp(0.5,0))
    itemNode:setPosition(G_getW(rewardBg)/2,itemNodeY)
    rewardBg:addChild(itemNode)

    for k, v in pairs(curReward) do
        local rewardItem = G_addItem(itemNode, self.layerNum, ccp((k - 1) * (itemW + itemSpace),5), itemW, v, {anchorCcp = ccp(0,0),isHideHasNum = true,isShowNum = true,touchNum = 1,showFdj=true})
    end
    if self.showVer == 1 then
        G_addLb(rewardBg, ccp(G_getW(rewardBg)/2,G_getH(rewardBg)-70), boxDesc, G_getLS(20,16), {anchorCcp = ccp(0.5,1), fColor=boxDescColor})
    end
    local lb1 = G_addWrapLb(rewardBg, ccp(G_getW(rewardBg)/2, lb1Y), getlocal("ac_rjdj_lb1"..self.verStr,{taskList[curBox].value1}), G_getLS(20,16), G_SW - 50, {anchorCcp=ccp(0.5,1), lbType="center", fColor=lb1Color})
    local lb2 = G_addLb(rewardBg, ccp(G_SW-30, G_getH(rewardBg)+5), lb2Sr, G_getLS(20,16), {anchorCcp = ccp(1,0), fColor=lb2Color})
    if self.showVer == 2 then
        if G_getLS(1, 2) == 1 then
            lb2:setVisible(false)

            local needNum = taskList[curBox].value1
    
            local lbNode = CCNode:create()
            lbNode:setAnchorPoint(ccp(0.5, 0.5))
            lbNode:setPosition(G_getW(rewardBg)/2, 40)
            rewardBg:addChild(lbNode)
            local nodeW = 0

            local lb21 = G_addLb(lbNode, ccp(nodeW, 0), getlocal("ac_rjdj_lbCharge1"), G_getLS(20,16), {anchorCcp = ccp(0, 0.5), fColor=ccc3(227, 139, 105)})
            nodeW = nodeW + G_getW(lb21)+5
            local lb22 = G_addLb(lbNode, ccp(nodeW, 0), math.min(vo.gems, needNum), G_getLS(20,16), {anchorCcp = ccp(0, 0.5), fColor=ccc3(75, 226, 125), boldFlag=true})
            nodeW = nodeW + G_getW(lb22)+5
            local lb23 = G_addLb(lbNode, ccp(nodeW, 0), getlocal("ac_rjdj_lbCharge2"), G_getLS(20,16), {anchorCcp = ccp(0, 0.5), fColor=ccc3(227, 139, 105)})
            nodeW = nodeW + G_getW(lb23)+5
            local lb24 = G_addLb(lbNode, ccp(nodeW, 0), math.max(0, needNum-vo.gems), G_getLS(20,16), {anchorCcp = ccp(0, 0.5), fColor=ccc3(75, 226, 125), boldFlag=true})
            nodeW = nodeW + G_getW(lb24)+5
            local lb25 = G_addLb(lbNode, ccp(nodeW, 0), getlocal("ac_rjdj_lbCharge3"), G_getLS(20,16), {anchorCcp = ccp(0, 0.5), fColor=ccc3(227, 139, 105)})
            nodeW = nodeW + G_getW(lb25)

            lbNode:setContentSize(CCSizeMake(nodeW, 1))
        else
            lb2:setAnchorPoint(ccp(0.5, 0))
            lb2:setPosition(G_getW(rewardBg)/2, 25)    
        end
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
            self:close()
            vipVoApi:showRechargeDialog(self.layerNum)
        elseif boxState[curBox] == "2" then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.rjdj then
                    acRjdjVoApi:updateData(sData.data.rjdj) 
                    FormatItem2(sData.data.rjdj.reward, true, true)
                    G_dadian2("ac_rjdj_boxReward_"..curBox,1)
                    self:updateUI()
                end
            end
            socketHelper:rjdj_task(curBox,realSwitchSubTab)
        end
    end
    G_addBtn(rewardBg, self.layerNum, ccp(G_getW(rewardBg)/2, btnY), rechargeBtnLb, "BtnRecharge.png", "BtnRecharge_Down.png", goToCharge, {anchorCcp=ccp(0.5,0),scale=0.9,enabled=rechargeEnable,fsize=G_getLS(20, 18)/0.9}) 

    --进度条
    if self.showVer == 1 then
        local proPic={}
        local proBg = G_addSp(self.UIBkg, ccp(G_SW/2, acH - G_is5x(885,785)), "ac_rjdj_proBg.png", {anchorCcp=ccp(0.5,0.5)})--acH - 725
        proPic[1] = G_addSp(proBg, ccp(40,G_getH(proBg)-80), "ac_rjdj_pro1.png", {anchorCcp=ccp(0.5,0.5)})
        proPic[2] = G_addSp(proBg, ccp(205,G_getH(proBg)-5), "ac_rjdj_pro2.png", {anchorCcp=ccp(0.5,0.5)})
        proPic[3] = G_addSp(proBg, ccp(400,G_getH(proBg)-60), "ac_rjdj_pro3.png", {anchorCcp=ccp(0.5,0.5)})
        proPic[4] = G_addSp(proBg, ccp(250,G_getH(proBg)-140), "ac_rjdj_pro4.png", {anchorCcp=ccp(0.5,0.5)})
        for k, v in pairs(boxState) do
            if v == "1" and k~= 1 then
                proPic[k-1]:setVisible(false)
            end
        end
    end

    --五个宝箱
    for k, vv in pairs(taskList) do
        local v = boxState[k]
        local boxPic = "ac_rjdj_box"..v..".png"
        if k == curBox and v == "1" then
            boxPic = "ac_rjdj_box2.png"
        end
        local function boxButton()
            local btnStr
            if v == "1" then
                btnStr = getlocal("confirm")
            elseif v == "2" then
                btnStr = getlocal("daily_scene_get")
            elseif v == "3" then
                btnStr = getlocal("activity_hadReward")
            end

            local function btnCallBack()
                self:updateUI()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acRjdjShowRewardSDX"
            --boxIndex,boxState,btnStr,btnCallBack
            local td = acRjdjShowRewardSDX:new(k,v,btnStr,btnCallBack)
            local titleStr = getlocal("ac_rjdj_lb5",{k})
            local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 540, height = 360, noTouch=true}
            td:init(params)
        end
        local boxBtn = G_addBtn(self.UIBkg, self.layerNum, boxPos[k], nil, boxPic, boxPic, boxButton, {anchorCcp=ccp(0.5,0.5),childNum = 5,scale=boxScale[k]}) 
        if v == "2" then
            if self.showVer == 2 then
                G_addOneEff(self.UIBkg, ccp(boxPos[k].x+10, boxPos[k].y+G_getH(boxBtn)/2-50), 9, "ac_rjdj_boxGlow", {startIdx = 0,isOne = false,delay = 0.1, scale = boxScale[k], childNum=6,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5, 0)})
            else
                local lightSp = CCSprite:createWithSpriteFrameName("ac_rjdj_boxBg.png")
                lightSp:setAnchorPoint(ccp(0.5,0.5))
                lightSp:setPosition(boxPos[k])
                self.UIBkg:addChild(lightSp, 4)
                lightSp:setScale(boxScale[k]*1.1)
                local acRotate = CCRotateBy:create(1,90)
                local acForever = CCRepeatForever:create(acRotate)
                lightSp:runAction(acForever)
            end
        end
        if self.showVer == 2 then
            -- 浪花
            G_addSp(boxBtn, ccp(G_getW(boxBtn)/2, G_getH(boxBtn)/2-40), "ac_rjdj_wave.png", {anchorCcp=ccp(0.5, 0.5),childNum=1})
            -- 天数
            local dayBg = G_addSp(boxBtn, ccp(G_getW(boxBtn)/2, 5), "ac_rjdj_dayBg.png", {anchorCcp=ccp(0.5, 1),childNum=2})
            G_addLb(dayBg, getCenterPoint(dayBg), getlocal("activity_sevendays_dayCount", {k}), G_getLS(20,16), {anchorCcp = ccp(0.5, 0.5)})
        end
    end

end

function acRjdjDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end

    if self:checkCanRefresh() == false then
        do return end
    end
    
    local vo = acRjdjVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self:checkCanRefresh() == true then
                --在此刷新
                self:initFlexibleUI()
            end
        end
    end
end

function acRjdjDialog:dispose()
    spriteController:removeTexture("public/acRjdj/ac_rjdj_bg.jpg")
    spriteController:removePlist("public/acRjdj/acRjdj.plist")
    spriteController:removeTexture("public/acRjdj/acRjdj.pvr.ccz")
    if self.showVer == 2 then
        G_rj("public/acRjdj/ac_rjdj_mainBg"..self.verStr..".jpg")
    end

    if self.closeCallFunc then
        self.closeCallFunc()
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    if self.UIBkg then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg=nil
    end
    self = nil

end

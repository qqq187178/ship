acAinltTab1=commonDialog:new()

function acAinltTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acAinltTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acAinltTab1:initTableView()
    G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(G_SW*0.5,0), {anchorCcp=ccp(0.5,0)})
    local sy=G_SH-295
    self.tvW=G_SW
    self.tvH=sy
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, 1)
end

function acAinltTab1:tvHandler(cell,idx,cellH)
    local vo=acAinltVoApi:getAcVo()
    local cfg=vo.acCfg
    local bkgSp=G_addSp_noPlist(self.bgLayer, "public/ac_ainlt_bkg.jpg", ccp(G_SW*0.5,self.tvH), {anchorCcp=ccp(0.5,1)})
    local effNode=CCNode:create()
    bkgSp:addChild(effNode, 10)
    self.effNode=effNode
    -- quan
    self.lSpTb={}
    local vo=acAinltVoApi:getAcVo()
    local posTb={ccp(324.5, 571.5), ccp(463, 526.5), ccp(535.5, 379.5),
                 ccp(461.5, 232.5), ccp(324.5, 194.5), ccp(178, 232.5),
                 ccp(105.5, 378), ccp(178.5, 525), ccp(324.5, 379.5)}
    for k,v in pairs(posTb) do
        local sx,sy=v.x-20, v.y-110
        local opNum=255
        if k<=vo.p then
            local picStr=k<9 and "ac_ainlt_light1.png" or "ac_ainlt_light2.png"
            local qSp=G_addSp(bkgSp, ccp(sx,sy), picStr, {anchorCcp=ccp(0.5,0.5)})
        else
            opNum=0
            local anSp=G_addSp(bkgSp, ccp(sx,sy-5), "ac_ainlt_ta"..k..".png", {anchorCcp=ccp(0.5,0.5)})
        end
        local lSp=G_addSp(bkgSp, ccp(sx,sy), "ac_ainlt_tb"..k..".png", {anchorCcp=ccp(0.5,0.5), opacity=opNum})
        table.insert(self.lSpTb, lSp)
    end

    -- pro
    local sy=self.tvH
    G_addLb(cell, ccp(30, sy), getlocal("ac_ainlt_lb5", {vo.curLv}), G_getLS(18,16), {anchorCcp=ccp(0,1)})
    sy=sy-32
    G_addLb(cell, ccp(30, sy-12), getlocal("ac_ainlt_lb4", {vo.curLv}), G_getLS(18,14), {fColor=G_ColorYellowPro, anchorCcp=ccp(0,1)})
    local proScale=580/409
    local proBkg=G_addSp(cell, ccp(25, sy), "ac_ainlt_pro2.jpg", {anchorCcp=ccp(0,0.5), scale=proScale})
    self.prop=G_addSp(cell, ccp(25, sy), "ac_ainlt_pro1.jpg", {anchorCcp=ccp(0,0.5)})
    self.prop:setScaleX(vo.curAiNum/vo.curMaxAiNum*proScale)
    G_addLb(cell, ccp(25+580*0.5, sy), vo.curAiNum.."/"..vo.curMaxAiNum, 18, {anchorCcp=ccp(0.5,0.5)})

    -- btn
    local btnStr1=getlocal("ac_ainlt_lb1", {1})
    local btnStr2=getlocal("ac_ainlt_lb1", {10})
    if base.harmonyversion == 1 then
        btnStr1=getlocal("sh_ac_tzdh_designBtn",{1})
        btnStr2=getlocal("sh_ac_tzdh_designBtn",{10})
        local rewardData = G_getShenHeAward(acAinltVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        local shenHeLb = GetTTFLabel(getlocal("sh_ac_ainlt_desc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        cell:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_SW*0.5, 150))
    end

    local costOne=cfg.cost
    if acAinltVoApi:isFree()==true then
        costOne=0
    end
    local descStr=getlocal("ac_ainlt_lb3", {0, vo.curLv})
    if vo.freeNum>0 then
        costOne=0
        descStr=getlocal("ac_ainlt_lb3", {vo.freeNum, vo.curLv})
    end

    local function buyFun(tag)
        if tag==10 and acAinltVoApi:isFree()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ainlt_lb11"),25)
            do return end
        end

        local costNum=tag==1 and costOne or cfg.mulCost
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.ainlt then
                acAinltVoApi:updateData(sData.data.ainlt)

                if costNum>0 then
                    local diffGems = playerVoApi:getGems()-costNum
                    playerVoApi:setValue("gems",diffGems)

                    G_dadian2(tag==1 and "acAinlt_btn1" or "acAinlt_btn2")
                end

                self.award = {}
                if base.harmonyversion == 1 and sData.data.ainlt.hReward then
                    local rd = FormatItem(sData.data.ainlt.hReward[1])[1]
                    table.insert(self.award, rd)
                    G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                end
                local rdTb=FormatItem(sData.data.ainlt.reward)
                for k, v in pairs(rdTb) do
                    local obj = v
                    table.insert(self.award, obj)
                    if obj.type == "h" then
                        heroVoApi:addSoul(obj.key, tonumber(obj.num))
                    else
                        G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                    end
                end
                
                self:playEff(tag)
            end
        end
        
        local function callFun()
            socketHelper:ainlt_lottery(tag, realSwitchSubTab)
        end
        if costNum>0 then
            G_checkGem(costNum,getlocal("ac_ainlt_lb2",{costNum}),self.layerNum+1,callFun)
        else
            callFun()
        end
    end

    if costOne==0 then
        G_addLb(cell, ccp(G_SW*0.25, 96), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
    else
        G_addSp(cell, ccp(G_SW*0.25-10, 93), "IconGold.png", {anchorCcp=ccp(1,0)})
        G_addLb(cell, ccp(G_SW*0.25-10, 96), costOne, G_getLS(20,16), {anchorCcp=ccp(0,0)})
    end
    G_addBtn(cell, self.layerNum+1, ccp(G_SW*0.25, 38), btnStr1, "ac_common_btn1.png", "ac_common_btn2.png", buyFun, {anchorCcp=ccp(0.5,0), tag=1})

    G_addSp(cell, ccp(G_SW*0.75-10, 93), "IconGold.png", {anchorCcp=ccp(1,0)})
    G_addLb(cell, ccp(G_SW*0.75-10, 96), cfg.mulCost, G_getLS(20,16), {anchorCcp=ccp(0,0)})
    G_addBtn(cell, self.layerNum+1, ccp(G_SW*0.75, 38), btnStr2, "ac_common_btn3.png", "ac_common_btn4.png", buyFun, {anchorCcp=ccp(0.5,0), tag=10})

    G_addLb(cell, ccp(G_SW*0.5, 25), descStr, G_getLS(20,14), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorYellowPro})

    -- reward histroy btn
    local btnSize=80
    G_addHistoryBtn2(11, cell, self.layerNum+1, 20+btnSize*0.5, 166+btnSize*0.5, {btnStr1, btnStr2}, "ac_ainlt_btn2.png", "", true)

    -- G_addBtn(cell, self.layerNum+1, ccp(20, 166), btnStr2, "ac_common_rank.png", "ac_common_rank.png", historyFun, {anchorCcp=ccp(0,0)})

    local function rewardFun()
        local str1=getlocal("ac_ainlt_lb6")
        local str2=getlocal("ac_ainlt_lb7")
        local rdTb1=cfg.rewardPool[1].reward
        local rdTb2=cfg.extraPool[1].reward
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 600), nil, nil, {str1, str2}, {rdTb1, rdTb2}, getlocal("ac_jjhd_award"))
    end
    G_addBtn(cell, self.layerNum+1, ccp(G_SW-20, 166), "", "ac_ainlt_btn1.png", "ac_ainlt_btn1.png", rewardFun, {anchorCcp=ccp(1,0)})

end

function acAinltTab1:playEffOne(callFun, tag)
    local vo=acAinltVoApi:getAcVo()
    local ixs=math.min(9, tag and tag or vo.p)
    local sp=self.lSpTb[ixs]
    local sx=G_getW(sp)*0.5
    local sy=G_getH(sp)*0.5
    sp:setOpacity(255)

    if ixs==9 or ixs==99 then
        local scale=1
        if ixs==99 then
            scale=1.5
        end
        G_addSp(sp, ccp(sx,sy), "ac_ainlt_b1.png", {anchorCcp=ccp(0.5,0.5)})
        G_addSp(sp, ccp(sx,sy), "ac_ainlt_tb"..ixs..".png", {anchorCcp=ccp(0.5,0.5)})
        local xzSp1=G_addSp(sp, ccp(sx,sy), "ac_ainlt_b2.png", {anchorCcp=ccp(0.5,0.5)})
        local xzSp2=G_addSp(sp, ccp(sx,sy), "ac_ainlt_b3.png", {anchorCcp=ccp(0.5,0.5)})
        E_rotateBy(xzSp1, 360, 12, {isForever=true, isRevert=true})
        E_rotateBy(xzSp2, 360, 12, {isForever=true})
        -- 序列帧播放速度0.05秒每张图
        G_addOneEff(sp, ccp(sx, sy), 13, "ac_ainlt_boom",{delay=0.05, isOne=true, scale=scale})

        local function callBack()
            callFun()
        end
        if callFun then
            E_dealyFun(sp, 0.05*13, callBack)
        end
        return
    end

    -- 核心：缩放300%-100%用时0.17秒，同时伴随淡入动画。
    local hxSp=G_addSp(sp, ccp(sx,sy), "ac_ainlt_tb"..ixs..".png", {anchorCcp=ccp(0.5,0.5), scale=3})
    E_scaleTo(hxSp, 1, 0.17)
    E_fadeIn(hxSp, 0.17)
    -- 光晕：比核心延迟0.07秒，缩放300%-100%用时0.17秒，同时伴随淡入动画。
    local gySp=G_addSp(sp, ccp(sx,sy), "ac_ainlt_a1.png", {anchorCcp=ccp(0.5,0.5), scale=3})
    E_scaleTo(gySp, 1, 0.17, nil, 0.07)
    E_fadeIn(gySp, 0.17, nil, 0.07)
    -- 旋转1和旋转2：比核心延迟0.14秒，缩放250%-100%用时0.17秒，同时伴随淡入动画。
    local xzSp1=G_addSp(sp, ccp(sx,sy), "ac_ainlt_a3.png", {anchorCcp=ccp(0.5,0.5), scale=2.5})
    E_scaleTo(xzSp1, 1, 0.17, nil, 0.14)
    E_fadeIn(xzSp1, 0.17, nil, 0.14)
    local xzSp2=G_addSp(sp, ccp(sx,sy), "ac_ainlt_a4.png", {anchorCcp=ccp(0.5,0.5), scale=2.5})
    E_scaleTo(xzSp2, 1, 0.17, nil, 0.14)
    E_fadeIn(xzSp2, 0.17, nil, 0.14)

    -- 旋转1和旋转2，分别顺时针和逆时针旋转，旋转速度12秒一圈。
    E_rotateBy(xzSp1, 360, 12, {isForever=true, isRevert=true})
    E_rotateBy(xzSp2, 360, 12, {isForever=true})

    local function callBack()
        callFun()
    end
    if callFun then
        E_dealyFun(self.effNode, 0.32, callBack)
    end
end

function acAinltTab1:playEff(tag)
    local vo=acAinltVoApi:getAcVo()
    local function showRewardFun()
        self.effNode:stopAllActions()
        self.effNode:removeFromParentAndCleanup(true)
        self.effNode = nil
        self.touchBkgSp:setPosition(ccp(9999,0))
        G_showRewardTip(self.award, true)
        self:updateUI()
    end

    if self.xx==nil then
        local touchBkgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),showRewardFun)
        touchBkgSp:setTouchPriority(-(self.layerNum-1)*20-33)
        local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
        touchBkgSp:setContentSize(rect)
        touchBkgSp:setOpacity(0)
        touchBkgSp:setAnchorPoint(ccp(0,0))
        self.touchBkgSp = touchBkgSp
        self.bgLayer:addChild(touchBkgSp,10)
    end
    self.touchBkgSp:setPosition(ccp(0,0))

    if tag==1 and vo.p~=0 then
        self:playEffOne(showRewardFun)
        return
    end

    local cx=324.5-20
    local cy=379.5-110
    -- 淡入动画：0.3秒
    local gqSp=G_addSp(self.effNode, ccp(cx, cy), "ac_ainlt_q.png", {anchorCcp=ccp(0.5,0.5), scale=2, opacity=0})
    E_fadeIn(gqSp, 0.3, nil, 0.31)

    local function tenFun()
        -- 圆圈边缘光：0.27秒后淡出，用时0.6秒。
        E_fadeOut(gqSp, 0.6, nil, 0.27)

        -- 收缩圈1：淡入，0.27秒，然后缩放：100%-0% 0.3秒
        local gqSp1=G_addSp(self.effNode, ccp(cx, cy), "ac_ainlt_q.png", {anchorCcp=ccp(0.5,0.5), scale=2})
        E_fadeIn(gqSp1, 0.27)
        E_scaleTo(gqSp1, 0, 0.3, nil, 0.27)

        -- 收缩圈2：延迟0.17秒后。然后淡入，0.27秒，然后缩放：100%-0% 0.3秒。
        local gqSp2=G_addSp(self.effNode, ccp(cx, cy), "ac_ainlt_q.png", {anchorCcp=ccp(0.5,0.5), scale=2})
        E_fadeIn(gqSp2, 0.27, nil, 0.17)
        E_scaleTo(gqSp2, 0, 0.3, nil, 0.44)

        -- 小图标移动动画：延迟0.33秒后，移动至核心位置（下层），移动用时0.33秒。
        for i=1,8 do
            local sp=self.lSpTb[i]
            E_moveTo(sp, ccp(cx, cy), 0.33, nil, 0.33)
        end
        -- 小图标移动至核心后播放核心点亮效果，放大至150%。
        self:playEffOne(showRewardFun, 99)

        -- -- 核心点亮效果播放时，中间的圆圈亮效果：
        -- -- 圆圈缩放至：X：55%  Y：59%  
        -- gqSp1:setScale(0.55)
        -- -- 淡入用时0.15秒。淡出用时0.6秒。
        -- E_fadeIn(gqSp1, 0.15)
        -- E_fadeOut(gqSp1, 0.6, nil, 0.15)

        -- gqSp2:setScale(0.55)
        -- -- 淡入用时0.15秒。淡出用时0.6秒。
        -- E_fadeIn(gqSp2, 0.15)
        -- E_fadeOut(gqSp2, 0.6, nil, 0.15)

        local function playFun()
            -- 圆圈边缘光：0.27秒后淡出，用时0.6秒。
        end
        E_dealyFun(self.effNode, 9*0.15+0.2, playFun)
    end

    for i=1,10 do
        local function playFun()
            if i<10 then
                self:playEffOne(nil, i)
            else
                tenFun()
            end
        end
        if i==10 then
            E_dealyFun(self.effNode, (i-1)*0.15+0.05*13, playFun)
        else
            E_dealyFun(self.effNode, (i-1)*0.15, playFun)
        end
    end    
end

function acAinltTab1:updateUI()
    local vo = acAinltVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acAinltTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

-- 活动 双12
acDouble12Dialog=commonDialog:new()

function acDouble12Dialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.sidx1=1
    self.sidx2=1
    G_ap("public/acDouble12/acDouble12")
    G_ap("public/shipFormation/acMining")
    G_ap("public/shipFormation/shipFormationImage")
    G_ap("public/shipFormation/shipFormationImage2")
    return nc
end

function acDouble12Dialog:initTableView()
    local vo = acDouble12VoApi:getAcVo()
    local acCfg = acDouble12VoApi:getCfg()
    local bkgSp = G_addSp_noPlist(self.bgLayer, "public/acDouble12/acDouble12Bkg.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH - 90), str, G_getLS(22,18), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center"})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-125), 2, "ac_double12_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(G_SW, G_SH-120), callFun, callFun2, G_SH-120, 1, {noBound=true})

end

function acDouble12Dialog:tvHandler(cell,idx,cellH)
    local vo = acDouble12VoApi:getAcVo()
    local acCfg = acDouble12VoApi:getCfg()
    local shopTb = acCfg.shop

    local tabPosTb = {
        ccp(79.5, G_SH-1136+884.5),
        ccp(200.5, G_SH-1136+814.5),
        ccp(321.5, G_SH-1136+884.5),
        ccp(442.5, G_SH-1136+814.5),
        ccp(562.5, G_SH-1136+884.5),
    }

    local function tabClkFun(a,b,tag)
        self.sidx1 = tonumber(tag)
        self:updateUI()
    end
    for i,v in ipairs(shopTb) do
        local btnSp = G_addSp(cell, tabPosTb[i], self.sidx1==i and "acDouble12_tab"..i..".png" or "acDouble12_tab11.png", {anchorCcp=ccp(0.5,0.5) , layerNum=self.layerNum, touchNum=2, callFun=tabClkFun, tag=i})

        if acDouble12VoApi:getStateByIdx(i, 1)==2 or acDouble12VoApi:getStateByIdx(i, 2)==2 or acDouble12VoApi:getStateByIdx(i, 3)==2 or acDouble12VoApi:getStateByIdx(i, 4)==2 then
            G_addSp(cell, ccp(G_getPx(btnSp)+55, G_getPy(btnSp)+66), "NumBg.png", {anchorCcp=ccp(1, 1), childNum=4, scale=0.7})
        end
    end

    local bkgSp = G_addSp(cell, ccp(G_SW/2,G_SH-300), "acDouble12_bkg.png", {anchorCcp=ccp(0.5,1), childNum=0})
    local function tabClkFun2(a,b,tag)
        self.sidx2 = tonumber(tag)
        self:updateUI()
    end
    local sy = G_getH(bkgSp) - 200
    local shopCfgTb = shopTb[self.sidx1]
    for i,v in ipairs(shopCfgTb) do
        local sx = 18 + (i-0.5)*102-6
        local btnSp = G_addSp(bkgSp, ccp(sx, sy), self.sidx2==i and "acDouble12_tab_a"..i..".png" or "acDouble12_tab_b"..i..".png", {anchorCcp=ccp(0.5,0.5) , layerNum=self.layerNum, touchNum=2, callFun=tabClkFun2, tag=i})
        if acDouble12VoApi:getStateByIdx(self.sidx1, i)==2 then
            G_addSp(btnSp, ccp(G_getW(btnSp),G_getH(btnSp)), "NumBg.png", {anchorCcp=ccp(1, 1), childNum=4, scale=0.7})
        end
    end

    local shopCfg = shopCfgTb[self.sidx2]

    local showLb = G_addLb(bkgSp, ccp(36, sy-88), getlocal("ac_double12_show"), 20, {anchorCcp=ccp(0,0.5), fColor=ccc3(161,71,8)})
    local goldSp = G_addSp(bkgSp, ccp(G_getPx(showLb)+G_getW(showLb)+5, G_getPy(showLb)), "IconGold.png", {anchorCcp=ccp(0,0.5), childNum=1})
    G_addLb(bkgSp, ccp(G_getPx(goldSp)+G_getW(goldSp)+5, G_getPy(showLb)), shopCfg.show, 42, {anchorCcp=ccp(0,0.5), childNum=3, fColor=ccc3(255,249,185)})
    G_addLb(bkgSp, ccp(G_getPx(goldSp)+G_getW(goldSp)+5+2, G_getPy(showLb)-2), shopCfg.show, 42, {anchorCcp=ccp(0,0.5), childNum=2, fColor=ccc3(102,70,34)})

    sy = sy - 216
    local iw = 80
    if shopCfg.exreward then
        local mx1,mx2
        local rdTb = FormatItem(shopCfg.exreward, true, true)
        for k,v in pairs(rdTb) do
            local sx = 10 + k * (iw + 10)
            mx1 = mx1 or sx
            mx2 = sx
            G_addItem(bkgSp,self.layerNum,ccp(sx,sy),iw,v,{anchorCcp=ccp(0.5,0.5), isShowNum=true})
        end

        local mx = (mx1 + mx2)*0.5
        G_addSp(bkgSp, ccp(mx1-iw*0.5, sy+iw*0.5+18), "acDouble12_point.png", {anchorCcp=ccp(0,0.5)})
        G_addLb(bkgSp, ccp(mx1-iw*0.5+12, sy+iw*0.5+18), getlocal("ac_double12_ewjs"), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
        if acDouble12VoApi:getStateByIdx(self.sidx1, shopCfg.exbug)==1 then
            local needCfg = shopTb[shopCfg.exbug][1]
            local index = needCfg.chargeCN
            if G_isGermony() == true then
                index = needCfg.chargeGM
            end
            local moneyNum,mType = G_getMoneyName(index)
            local needStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
            G_addLb(bkgSp, ccp(mx-55, sy-iw*0.5-5), getlocal("ac_double12_need", {needStr}), G_getLS(20,18), {anchorCcp=ccp(0,1), fColor=ccc3(254,238,126)})
        -- else
        --     G_addLb(cell, ccp(mx, sy-iw*0.5-5), getlocal("command_finish_tip"), 20, {anchorCcp=ccp(0.5,1)})
        end
    end

    local rdTb = FormatItem(shopCfg.reward, true, true)
    for k,v in pairs(rdTb) do
        local sx = (shopCfg.exreward and 220 or 10) + k * (iw + 10)
        G_addItem(bkgSp,self.layerNum,ccp(sx,sy),iw,v,{anchorCcp=ccp(0.5,0.5), isShowNum=true})
    end
    G_addSp(bkgSp, ccp(220 + iw*0.5, sy+iw*0.5+18), "acDouble12_point.png", {anchorCcp=ccp(0,0.5)})
    G_addLb(bkgSp, ccp(220 + iw*0.5+12, sy+iw*0.5+18), getlocal("ac_jjhd_award"), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})

    local index = shopCfg.chargeCN
    if G_isGermony() == true then
        index = shopCfg.chargeGM
    end
    local buyFunc = function()
        local parStr=(zgmatchCfg.double12+index-1).."_"..self.sidx1.."_"..self.sidx2
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data and sData.data.double12 then
                        acDouble12VoApi:updateData(sData.data.double12)
                    end
                end
                G_closeAllCommonDialog()
            end
            socketHelper:double12_testCharge(parStr,callBack)
            ----- 直购测试接口 --------
        else
            G_gotoPay(index,parStr,self.layerNum)
            G_closeAllCommonDialog()
        end
    end

    local function drawFun()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.double12 then
                    acDouble12VoApi:updateData(sData.data.double12)
                    if sData.data.double12.reward then
                        FormatItem2(sData.data.double12.reward,true,true)
                    end
                    self:updateUI()
                    G_dadian2("ac_double12_draw"..self.sidx1.."_"..self.sidx2)
                end
            end
        end
        socketHelper:double12_reward(self.sidx1, self.sidx2, requestCallBack)
    end
    
    local bx = 320
    local by = 166
    local state = acDouble12VoApi:getStateByIdx(self.sidx1, self.sidx2)
    local buyBtn,buyBtnMenu,buybtnLb
    local function nilFun()
    end
    if state==4 then
        buyBtn,buyBtnMenu,buybtnLb = G_addBtn(bkgSp,self.layerNum,ccp(bx,by),getlocal("hasBuy"),"acDouble12_btn.png","acDouble12_btn.png",nilFun,{anchorCcp=ccp(0.5,0.5)})
        buyBtn:setEnabled(false)
    elseif state==3 then
        buyBtn,buyBtnMenu,buybtnLb = G_addBtn(bkgSp,self.layerNum,ccp(bx,by),getlocal("activity_hadReward"),"acDouble12_btn.png","acDouble12_btn.png",nilFun,{anchorCcp=ccp(0.5,0.5)})
        buyBtn:setEnabled(false)
    elseif state==2 then
        buyBtn,buyBtnMenu,buybtnLb = G_addBtn(bkgSp,self.layerNum,ccp(bx,by),getlocal("daily_scene_get"),"acDouble12_btn.png","acDouble12_btn.png",drawFun,{anchorCcp=ccp(0.5,0.5)})
    else
        local moneyNum,mType = G_getMoneyName(index)
        buyBtn,buyBtnMenu,buybtnLb = G_addBtn(bkgSp,self.layerNum,ccp(bx,by),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"acDouble12_btn.png","acDouble12_btn.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})

        local vipPointNum=shopCfg.vipCN
        if G_isZhCN() == false then
            vipPointNum=shopCfg.vipGM
        end

        -- vip点数
        local vipSp=G_addSp(bkgSp, ccp(bx+120, by), "vipPoint.png" , {anchorCcp=ccp(0,0.5), scale=0.5})
        local addVipLb=G_addLb(bkgSp, ccp(G_getPx(vipSp)+G_getW(vipSp)*0.5+5, by), vipPointNum, 20, {anchorCcp=ccp(0,0.5)})
    end
    buybtnLb:setPositionY(G_getPy(buybtnLb)+3)
    buybtnLb:setColor(ccc3(102,58,4))
end

function acDouble12Dialog:updateUI()
    local vo = acDouble12VoApi:getAcVo()
    if vo and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acDouble12Dialog:dispose()
    G_rp("public/acDouble12/acDouble12")
    G_rp("public/shipFormation/acMining")
    G_rp("public/shipFormation/shipFormationImage")
    G_rp("public/shipFormation/shipFormationImage2")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
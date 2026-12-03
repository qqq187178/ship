acYfqhTab1=commonDialog:new()

function acYfqhTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acYfqhTab1:init(layerNum,parent)
    local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()

    
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.appear = vo.appear
    local str = "ac_yfqh_banner.png"
    local infoStr = "ac_yfqh_info"
    if self.appear > 1 then
        str = "ac_yfqh_banner_v"..self.appear..".png"
        infoStr = "ac_yfqh_v2_info"
    end
    local banner = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), str, {anchorCcp=ccp(0.5,1),childNum=-1})
    self.wavePic = G_addOneEff(banner, ccp(9999,9999), 13, "ac_yfqh_oc",{opacity=0,childNum=1,startIdx=0,anchorCcp=ccp(0,0),delay=0.1,childNum=1})
    G_addSp(banner, ccp(G_getW(banner),0), "ac_yfqh_banner1.png", {anchorCcp=ccp(1,0),childNum=2})

    local lb1,lb2 = G_addAcTime(banner, vo.st, vo.acEt, ccp(G_getW(banner)-60,G_getH(banner)-100+G_getLS(14,11)), {anchorCcp=ccp(1,0.5),type=1,childNum=99})
    lb1:setColor(G_textColor)
    lb2:setColor(G_textColor)
    G_addInfoBtn(banner, self.layerNum, ccp(G_getW(banner)-5,G_getH(banner)-100), 6, infoStr, {anchorCcp=ccp(1,0.5),touchNum=9,childNum=99})

    self:initTableView()
    return self.bgLayer
end

function acYfqhTab1:initTableView()
    local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()

    local curLv = 0
    for k, v in pairs(acCfg.lvList) do
        if vo.exp >= v.exp then
            curLv = v.lv
        end
    end
    local lb1 = "ac_yfqh_lb1"
    local lb2 = "ac_yfqh_lb2"
    local lb3 = "ac_yfqh_lb3"
    local lb4 = "ac_yfqh_lb4"
    local str = "ac_yfqh_gemBgTop.png"
    local zgTopStr = "ac_yfqh_zgBgTop.png"
    if self.appear > 1 then
        lb1 = "ac_yfqh_lb1_v"..self.appear
        lb2 = "ac_yfqh_lb2_v"..self.appear
        lb3 = "ac_yfqh_lb3_v"..self.appear
        lb4 = "ac_yfqh_lb4_v"..self.appear
        str = "ac_yfqh_gemBgTop_v"..self.appear..".png"
        zgTopStr = "ac_yfqh_zgBgTop_v"..self.appear..".png"
    end
    self.bgPosX={10,65,255,445}
    local bg1 = G_addSp(self.bgLayer, ccp(self.bgPosX[1],G_SH-390), "ac_yfqh_rankBgTop.png", {anchorCcp=ccp(0,1)})
    local bg2 = G_addSp(self.bgLayer, ccp(self.bgPosX[2],G_SH-390), "ac_yfqh_nBgTop.png", {anchorCcp=ccp(0,1)})
    local bg3 = G_addSp(self.bgLayer, ccp(self.bgPosX[3],G_SH-390), str, {anchorCcp=ccp(0,1)})
    local bg4 = G_addSp(self.bgLayer, ccp(self.bgPosX[4],G_SH-390), zgTopStr, {anchorCcp=ccp(0,1)})
    G_addLb(bg1, ccp(G_getW(bg1)/2,G_getH(bg1)/2), getlocal(lb1), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})
    G_addLb(bg2, ccp(G_getW(bg2)/2,G_getH(bg2)/2), getlocal(lb2), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})
    G_addLb(bg3, ccp(G_getW(bg3)/2,G_getH(bg3)/2), getlocal(lb3), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})
    G_addLb(bg4, ccp(G_getW(bg4)/2,G_getH(bg4)/2), getlocal(lb4), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})

    self.red0 = G_addSp(bg2, ccp(G_getW(bg2), G_getH(bg2)), "newNumBg.png", {anchorCcp=ccp(1, 1), scale=1})
    self.red1 = G_addSp(bg3, ccp(G_getW(bg3), G_getH(bg3)), "newNumBg.png", {anchorCcp=ccp(1, 1), scale=1})
    self.red2 = G_addSp(bg4, ccp(G_getW(bg4), G_getH(bg4)), "newNumBg.png", {anchorCcp=ccp(1, 1), scale=1})

    self.red0:setVisible(false)
    self.red1:setVisible(false)
    self.red2:setVisible(false)
    if curLv > 0 and curLv <= #vo.r then
		for i = 1, curLv, 1 do
            if vo.r[i][1] == 0 then
                self.red0:setVisible(true)
            end
			if(vo.u == 1 and vo.r[i][2] == 0) then
				self.red1:setVisible(true)
			end
            if (vo.ch == 1 and vo.r[i][3] == 0) then
                self.red2:setVisible(true)
            end
		end
	end

    if vo.u == 0 then
        local function btnFun()
            if playerVoApi:getGems()<acCfg.unlockGem then
                local function jumpGemDlg()
                    G_closeAllCommonDialog()
                    vipVoApi:showRechargeDialog(self.layerNum+2)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1)
    
                do
                    return
                end
            end
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.yfqh then
                    acYfqhVoApi:updateData(sData.data.yfqh) 
                    self:updateUI()
                    if self.gemBtn then
                        self.gemBtn:setPosition(9999,9999)
                    end
                    playerVoApi:setGems(playerVoApi:getGems()-acCfg.unlockGem)
                end
            end
            socketHelper:yfqh_unlockGem(realSwitchSubTab)
        end
        local function sureandcancle()
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),btnFun,getlocal("dialog_title_prompt"),getlocal("ac_yfqh_hint",{acCfg.unlockGem}),nil,self.layerNum+1)
        end
        local str = "ac_yfqh_gemBtn.png"
        if self.appear > 1 then
            str = "ac_yfqh_gemBtn_v"..self.appear..".png"
        end
        local btn = G_addBtn(bg3, self.layerNum+1, ccp(G_getW(bg3)/2,G_getH(bg3)/2), nil, str, str, sureandcancle, {anchorCcp=ccp(0.5,0.5)})
        G_addSp(btn, ccp(G_getW(btn)/2,G_getH(btn)/2+3), "IconGold.png", {anchorCcp=ccp(1,0.5)})
        G_addLb(btn, ccp(G_getW(btn)/2,G_getH(btn)/2+3), acCfg.unlockGem, 18, {anchorCcp=ccp(0,0.5)})
        self.gemBtn = btn
        
    end

    if vo.ch == 0 then
        local function btnFun()
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.yfqh then
                        G_closeAllCommonDialog()
                    end
                end
                socketHelper:yfqh_test(realSwitchSubTab)
                ----- 直购测试接口 --------
            else
                local parStr=(zgmatchCfg.yfqh+acCfg.unlockCharge-1).."_1"
                if acCfg.unlockCharge >= 7 then
                    vipVoApi:gotoRecharge_forZeroPay(acCfg.unlockCharge, parStr)
                else
                    G_goZeroPay(acCfg.unlockCharge,parStr,self.layerNum)
                end
                G_closeAllCommonDialog()
            end
        end
        local str = "ac_yfqh_zgBtn.png"
        if self.appear > 1 then
            str = "ac_yfqh_zgBtn_v"..self.appear..".png"
        end
        local btn = G_addBtn(bg4, self.layerNum+1, ccp(G_getW(bg4)/2,G_getH(bg4)/2), nil, str, str, btnFun, {anchorCcp=ccp(0.5,0.5)})
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType = payCfg.moneyType[GetMoneyName()]
        local moneyNum
        if acCfg.unlockCharge >= 7 then
            moneyNum=discountTb[acCfg.unlockCharge].rmb
        else
            moneyNum=G_getMoney_ac(acCfg.unlockCharge)
        end
        G_addWrapLb(btn, ccp(G_getW(btn)/2,G_getH(btn)/2+3), moneyNum..mType, 18, G_getW(btn), {anchorCcp=ccp(0.5,0.5),lbType="center"})
    end

    self.tvLen = #acCfg.lvList - 1
    self.tvH = 90
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,100), self.layerNum+1, CCSizeMake(G_SW, G_SH-540), callFun, callFun2, self.tvH, self.tvLen)

    local temp = 0
    for k, v in pairs(vo.r) do
        if v[1] == 0 or (vo.u == 1 and v[2] == 0) or (vo.ch == 1 and v[3] == 0) then
            temp = k - 1
            break
        end
    end
    local showLv = math.min(temp,curLv)
    local tvPosY = math.min(G_SH-2700 + self.tvH * showLv,0)
    self.tv:recoverToRecordPoint(ccp(0,tvPosY))
    
    self:showSth1()
    self:showSth2()

end

function acYfqhTab1:tvHandler(cell,idx,cellH)
    local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()
    local curLv = 0
    for k, v in pairs(acCfg.lvList) do
        if vo.exp >= v.exp then
            curLv = v.lv
        end
    end
    local picState = 1
    if curLv == idx+1 then
        picState = 0
    end
    local lockStr = "ac_yfqh_lock.png"
    local str = "ac_yfqh_gemBg"..picState..".png"
    local nBgStr = "ac_yfqh_nBg"..picState..".png"
    local zgBgStr = "ac_yfqh_zgBg"..picState..".png"
    local rankBgStr = "ac_yfqh_rankBg"..picState..".png"
    if self.appear > 1 then
        lockStr = "ac_yfqh_lock_v"..self.appear..".png"
        str =  "ac_yfqh_gemBg" ..picState .. "_v"..self.appear..".png"
        nBgStr = "ac_yfqh_nBg" ..picState .. "_v"..self.appear..".png"
        zgBgStr = "ac_yfqh_zgBg" ..picState .. "_v"..self.appear..".png"
        rankBgStr = "ac_yfqh_rankBg" ..picState .. "_v"..self.appear..".png"
    end
    local rankBg = G_addSp(cell, ccp(self.bgPosX[1],cellH/2), rankBgStr, {anchorCcp=ccp(0,0.5)})
    local bg1 = G_addSp(cell, ccp(self.bgPosX[2],cellH/2), nBgStr, {anchorCcp=ccp(0,0.5)})
    local bg2 = G_addSp(cell, ccp(self.bgPosX[3],cellH/2), str, {anchorCcp=ccp(0,0.5)})
    local bg3 = G_addSp(cell, ccp(self.bgPosX[4],cellH/2), zgBgStr, {anchorCcp=ccp(0,0.5)})
    if vo.u == 0 then
        G_addSp(bg2, ccp(G_getW(bg2),G_getH(bg2)), lockStr, {anchorCcp=ccp(1,1),childNum=999})
    end
    if vo.ch == 0 then
        G_addSp(bg3, ccp(G_getW(bg3),G_getH(bg3)), lockStr, {anchorCcp=ccp(1,1),childNum=999})
    end

    local rankLb = G_addLb(rankBg, ccp(G_getW(rankBg)/2,G_getH(rankBg)/2), idx+1, 22, {anchorCcp=ccp(0.5,0.5)})
    if curLv >= idx + 1 then -- 
        rankLb:setColor(ccc3(243,209,92))
    else
        G_addSp(bg1, ccp(G_getW(bg1),G_getH(bg1)), "ac_yfqh_block.png", {anchorCcp=ccp(1,1),childNum=555})
        G_addSp(bg2, ccp(G_getW(bg2),G_getH(bg2)), "ac_yfqh_block.png", {anchorCcp=ccp(1,1),childNum=555})
        G_addSp(bg3, ccp(G_getW(bg3),G_getH(bg3)), "ac_yfqh_block.png", {anchorCcp=ccp(1,1),childNum=555})
    end

    if curLv >= idx + 1 and (vo.r[idx+1][1] == 0 or (vo.u == 1 and vo.r[idx+1][2] == 0) or (vo.ch == 1 and vo.r[idx+1][3] == 0)) then -- 
        G_addSp(rankBg, ccp(G_getW(rankBg)+5,G_getH(rankBg)+5), "ac_yfqh_rankBgGlow.png", {anchorCcp=ccp(1,1),childNum=999})
    end

    local iconW = 65
    local posX = 20
    
    for k, v in pairs(FormatItem(acCfg.lvList[idx+1].freeReward,nil,true)) do
        local canReward = false
        for m, n in pairs(vo.r) do
            if m <= curLv then
                if n[1] == 0 then
                    canReward = true
                end
            end
        end
        local function callFun()
            if canReward == true then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.yfqh then
                        acYfqhVoApi:updateData(sData.data.yfqh) 
                        FormatItem2(sData.data.yfqh.reward, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:yfqh_reward(1,realSwitchSubTab)
                return false
            else
                return true
            end 
        end
        local item = G_addItem(bg1, self.layerNum, ccp(posX,G_getH(bg1)/2), iconW, v, {anchorCcp=ccp(0,0.5),isShowNum=true,callFun=callFun})
        if vo.r[idx+1][1] == 1 then
            G_addSp(bg1, ccp(posX+iconW/2,G_getH(bg1)/2), "ac_yfqh_gou.png", {anchorCcp=ccp(0.5,0.5)})
        end
        if not canReward then
            if v.type == "p" then
                G_showPropDetail2(v.key,item,nil,nil,self.layerNum,88,0,nil,-(self.layerNum-1)*20-4)
            end
        end
        posX = posX + 70
    end
    local posX = 20
    for k, v in pairs(FormatItem(acCfg.lvList[idx+1].gemReward,nil,true)) do
        local canReward = false
        for m, n in pairs(vo.r) do
            if m <= curLv then
                if n[2] == 0 and vo.u == 1 then
                    canReward = true
                end
            end
        end
        local function callFun()
            if canReward == true then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.yfqh then
                        acYfqhVoApi:updateData(sData.data.yfqh) 
                        FormatItem2(sData.data.yfqh.reward, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:yfqh_reward(2,realSwitchSubTab)
                return false
            else
                return true
            end 
        end
        local item = G_addItem(bg2, self.layerNum, ccp(posX,G_getH(bg2)/2), iconW, v, {anchorCcp=ccp(0,0.5),isShowNum=true,callFun=callFun})
        if vo.r[idx+1][2] == 1 then
            G_addSp(bg2, ccp(posX+iconW/2,G_getH(bg2)/2), "ac_yfqh_gou.png", {anchorCcp=ccp(0.5,0.5)})
        end
        if not canReward then
            if v.type == "p" then
                G_showPropDetail2(v.key,item,nil,nil,self.layerNum,88,0,nil,-(self.layerNum-1)*20-4)
            end
        end
        posX = posX + 70 
    end
    local posX = 20
    for k, v in pairs(FormatItem(acCfg.lvList[idx+1].chargeReward,nil,true)) do
        local canReward = false
        for m, n in pairs(vo.r) do
            if m <= curLv then
                if n[3] == 0 and vo.ch == 1 then
                    canReward = true
                end
            end
        end
        local function callFun()
            if canReward == true then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.yfqh then
                        acYfqhVoApi:updateData(sData.data.yfqh) 
                        FormatItem2(sData.data.yfqh.reward, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:yfqh_reward(3,realSwitchSubTab)
                return false
            else
                return true
            end 
        end
        local item = G_addItem(bg3, self.layerNum, ccp(posX,G_getH(bg3)/2), iconW, v, {anchorCcp=ccp(0,0.5),isShowNum=true,callFun=callFun})
        if vo.r[idx+1][3] == 1 then
            G_addSp(bg3, ccp(posX+iconW/2,G_getH(bg3)/2), "ac_yfqh_gou.png", {anchorCcp=ccp(0.5,0.5)})
        end
        if not canReward then
            if v.type == "p" then
                G_showPropDetail2(v.key,item,nil,nil,self.layerNum,88,0,nil,-(self.layerNum-1)*20-4)
            end
        end
        posX = posX + 70
    end
end

function acYfqhTab1:showSth1() --燃油相关

    if self.UIBkg1 ~= nil then
        self.UIBkg1:removeFromParentAndCleanup(true)
        self.UIBkg1 = nil
    end
    self.UIBkg1 = CCNode:create()
    self.UIBkg1:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg1,2)

    local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()

    local curLv = 0
    local curGoal = acCfg.lvList[1].exp
    local curPro = vo.exp
    local btnStr,btnPic,btnFun,btnEnable
    for k, v in pairs(acCfg.lvList) do
        if vo.exp >= v.exp then
            curLv = v.lv
            if k ~= #acCfg.lvList then
                curGoal = acCfg.lvList[k+1].exp - acCfg.lvList[k].exp
                curPro = vo.exp - v.exp
            end
        end
    end
    local btnLb1 = "ac_yfqh_btnLb1"
    local btnLb2 = "ac_yfqh_btnLb2"
    local btnLb3 = "ac_yfqh_btnLb3"
    if self.appear > 1 then
        btnLb1 = "ac_yfqh_btnLb1_v"..self.appear
        btnLb2 = "ac_yfqh_btnLb2_v"..self.appear
        btnLb3 = "ac_yfqh_btnLb3_v"..self.appear
    end


    if curLv < #acCfg.lvList then --显示燃油加速
        local n = 1
        btnStr = getlocal(btnLb1)
        if vo.item >= 10 and vo.item < 100 then
            n = 10
            btnStr = getlocal(btnLb2)
        elseif vo.item >= 100 then
            n = 100
            btnStr = getlocal(btnLb3)
        end

        local function btnFun1()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.yfqh then
                    acYfqhVoApi:updateData(sData.data.yfqh) 
                    -- self:updateUI()
                    self:playShipEff(n)
                    self:playNumEff(sData.data.yfqh.e,curPro,curLv)
                end
            end
            socketHelper:yfqh_use(n,realSwitchSubTab)
        end
        self.proLb1 = G_addLb(self.UIBkg1, ccp(G_SW-160,G_SH-240), getlocal("ac_tzjw_lv",{curLv+1}), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(0,0,0)})
        AddProgramTimer(self.UIBkg1, ccp(G_SW-160,G_SH-260), 121, 122, " ", "ac_yfqh_proBg.png", "ac_yfqh_pro.png", 123, 1,1,nil,nil, 1)
        self.timerSpriteLv = tolua.cast(self.UIBkg1:getChildByTag(121), "CCProgressTimer")
        self.timerSpriteLv:setPercentage(curPro/curGoal * 100)
        self.proLb =  G_addLb(self.UIBkg1, ccp(G_SW-160,G_SH-280), getlocal("ac_qgjz_lb15",{curPro,curGoal}), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(0,0,0)})
        btnPic = "newUI_btn3.png"
        btnFun = btnFun1
        if vo.item < 1 then
            btnEnable = false
        else
            btnEnable = true
        end
    else --显示燃油兑换道具
        local function btnFun2()
            local function callBack()
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.yfqh then
                        acYfqhVoApi:updateData(sData.data.yfqh) 
                        FormatItem2(sData.data.yfqh.reward, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:yfqh_exchangeoil(realSwitchSubTab)
            end
            local item = FormatItem(acCfg.exchangeProp)[1]
            local costItem = FormatItem(acCfg.drawProp)[1]
            item.num = item.num * vo.item
            local costItem = {num = vo.item,pic = costItem.pic }
            local btnStr = getlocal("code_gift")
            local btnPic = "newUI_btn2.png"
            local td = acYfqhExchangeSDialog:new(item,callBack,nil,costItem,sliderMin,btnStr,btnPic)
            local params = {layerNum = self.layerNum+2, titleStr = getlocal("code_gift"), width = 560, height = 380}
            td:init(params)
        end
        G_addItem(self.UIBkg1, self.layerNum+1, ccp(G_SW-250,G_SH-250), 70, FormatItem(acCfg.drawProp)[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true})
        G_addSp(self.UIBkg1, ccp(G_SW-160,G_SH-250), "ac_yfqh_a1.png", {anchorCcp=ccp(0.5,0.5)})
        G_addItem(self.UIBkg1, self.layerNum+1, ccp(G_SW-70,G_SH-250), 70, FormatItem(acCfg.exchangeProp)[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true})
        btnStr = getlocal("code_gift")
        btnPic = "newUI_btn2.png"
        btnFun = btnFun2
        if vo.item < 1 then
            btnEnable = false
        else
            btnEnable = true
        end
    end
    local function showBuyDialog()
        if playerVoApi:getGems()<acCfg.cost then
            local function jumpGemDlg()
                G_closeAllCommonDialog()
                vipVoApi:showRechargeDialog(self.layerNum+2)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+2)

            do
                return
            end
        end
        local function sureFun(costNum)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.yfqh then
                    acYfqhVoApi:updateData(sData.data.yfqh) 
                    -- FormatItem2(sData.data.yfqh.reward, true, true)
                    playerVoApi:setGems(playerVoApi:getGems()-costNum*acCfg.cost)
                    self:updateUI()
                end
            end
            socketHelper:yfqh_buyoil(costNum,realSwitchSubTab)
        end
        local function callBack(costNum)
            local function sure()
                sureFun(costNum)
            end
            local str = "ac_yfqh_hint1"
            if self.appear > 1 then
                str = "ac_yfqh_hint1_v"..self.appear
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sure,getlocal("dialog_title_prompt"),getlocal(str,{costNum,costNum*acCfg.cost}),nil,self.layerNum+2)
        end
        local sliderMax,sliderMin
        local item = FormatItem(acCfg.drawProp)[1]
        local costItem = {num = acCfg.cost,pic = "IconGold.png"}
        sliderMin = 1
        sliderMax = math.floor(playerVoApi:getGems()/acCfg.cost)
        local td = acYfqhExchangeSDialog:new(item,callBack,sliderMax,costItem,sliderMin)
        local params = {layerNum = self.layerNum+2, titleStr = getlocal("buy"), width = 560, height = 450}
        td:init(params)
    end
    local str = "ac_yfqh_ship.png"
    self.shipPic = G_addSp(self.UIBkg1, ccp(154,G_SH-335), str, {childNum=999,anchorCcp=ccp(0.5,0),scale=0.8})
    if self.appear > 1 then
        str = "ac_yfqh_ship_v"..self.appear..".png"
        self.shipPic = G_addSp(self.UIBkg1, ccp(174,G_SH-263), str, {childNum=999,anchorCcp=ccp(0.5,0.5),scale=1})
    end


    G_addBtn(self.UIBkg1, self.layerNum+1, ccp(G_SW-160,G_SH-345), btnStr, btnPic, btnPic, btnFun, {anchorCcp=ccp(0.5,0),enabled=btnEnable})


    local itembg = G_addScale9Sp(self.UIBkg1, ccp(G_SW-160,G_SH-355), "BlackAlphaBg.png", CCRect(15, 15, 5, 5), CCSizeMake(110, 22), {anchorCcp=ccp(0.5,1),layerNum=self.layerNum+1,touchNum=9,callFun=showBuyDialog} )
    G_addItem(itembg, self.layerNum+1, ccp(0,G_getH(itembg)/2), 40, FormatItem(acCfg.drawProp)[1], {anchorCcp=ccp(0.5,0.5),isNoBg=true})
    G_addBtn(itembg, self.layerNum+1, ccp(G_getW(itembg),G_getH(itembg)/2), nil, "newUI_plusBtn.png", "newUI_plusBtn.png", showBuyDialog, {anchorCcp=ccp(0.5,0.5),scale=1})
    G_addLb(itembg, ccp(G_getW(itembg)/2,G_getH(itembg)/2), vo.item, 20, {anchorCcp=ccp(0.5,0.5)})

end

function acYfqhTab1:showSth2(forceRefresh) --大奖
    local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()
    local curShowIdx = acCfg.bigLv
    for i = acCfg.bigLv, #acCfg.lvList, acCfg.bigLv do
        if self:getTvIdx() < i then
            curShowIdx = i
            break
        end
    end
    local curLv = 0
    for k, v in pairs(acCfg.lvList) do
        if vo.exp >= v.exp then
            curLv = v.lv
        end
    end
    if self.curReward and self.curReward == curShowIdx and forceRefresh ~= true then
        return
    else
        if self.UIBkg2 ~= nil then
            self.UIBkg2:removeFromParentAndCleanup(true)
            self.UIBkg2 = nil
        end
        self.UIBkg2 = CCNode:create()
        self.UIBkg2:setPosition(0,0)
        self.bgLayer:addChild(self.UIBkg2,2)
        self.curReward = curShowIdx

        local bg0 = G_addSp(self.UIBkg2, ccp(self.bgPosX[1],0), "ac_yfqh_rankBgS.png", {anchorCcp=ccp(0,0)})
        local bg1 = G_addSp(self.UIBkg2, ccp(self.bgPosX[2],0), "ac_yfqh_nBgS.png", {anchorCcp=ccp(0,0)})
        local bg2 = G_addSp(self.UIBkg2, ccp(self.bgPosX[3],0), "ac_yfqh_gemBgS.png", {anchorCcp=ccp(0,0)})
        local bg3 = G_addSp(self.UIBkg2, ccp(self.bgPosX[4],0), "ac_yfqh_zgBgS.png", {anchorCcp=ccp(0,0)})
        local lockStr = "ac_yfqh_lock.png"
        if self.appear > 1 then
            lockStr = "ac_yfqh_lock_v"..self.appear..".png"
        end
        if vo.u == 0 then
            G_addSp(bg2, ccp(G_getW(bg2),G_getH(bg2)), lockStr, {anchorCcp=ccp(1,1),childNum=999,scale=1.05})
        end
        if vo.ch == 0 then
            G_addSp(bg3, ccp(G_getW(bg3),G_getH(bg3)), lockStr, {anchorCcp=ccp(1,1),childNum=999,scale=1.05})
        end

        local rankLb = G_addLb(bg0, ccp(G_getW(bg0)/2,G_getH(bg0)/2), curShowIdx, 22, {anchorCcp=ccp(0.5,0.5)})
        if curLv >= curShowIdx then
            rankLb:setColor(ccc3(243,209,92))
        else
            G_addSp(bg1, ccp(G_getW(bg1),G_getH(bg1)), "ac_yfqh_block.png", {anchorCcp=ccp(1,1),childNum=555,scale=1.05})
            G_addSp(bg2, ccp(G_getW(bg2),G_getH(bg2)), "ac_yfqh_block.png", {anchorCcp=ccp(1,1),childNum=555,scale=1.05})
            G_addSp(bg3, ccp(G_getW(bg3),G_getH(bg3)), "ac_yfqh_block.png", {anchorCcp=ccp(1,1),childNum=555,scale=1.05})
        end
        if curLv >= curShowIdx and (vo.r[curShowIdx][1] == 0 or (vo.u == 1 and vo.r[curShowIdx][2] == 0) or (vo.ch == 1 and vo.r[curShowIdx][3] == 0)) then
            G_addSp(bg0, ccp(G_getW(bg0)+5,G_getH(bg0)+5), "ac_yfqh_rankBgGlow.png", {anchorCcp=ccp(1,1),childNum=999,scale=1.05})
        end

        local iconW = 65
        local posX = 20
        for k, v in pairs(FormatItem(acCfg.lvList[curShowIdx].freeReward,nil,true)) do
            local function callFun()
                if vo.r[curShowIdx][1] == 0 and curLv >= curShowIdx then
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.yfqh then
                            acYfqhVoApi:updateData(sData.data.yfqh) 
                            FormatItem2(sData.data.yfqh.reward, true, true)
                            self:updateUI()
                        end
                    end
                    socketHelper:yfqh_reward(1,realSwitchSubTab)
                    return false
                else
                    return true
                end 
            end
            local item = G_addItem(bg1, self.layerNum, ccp(posX,G_getH(bg1)/2), iconW, v, {anchorCcp=ccp(0,0.5),isShowNum=true,callFun=callFun})
            if vo.r[curShowIdx][1] == 1 then
                G_addSp(bg1, ccp(posX+iconW/2,G_getH(bg1)/2), "ac_yfqh_gou.png", {anchorCcp=ccp(0.5,0.5)})
            end
            if vo.r[curShowIdx][1] == 0 and curLv >= curShowIdx then
            else
                if v.type == "p" then
                    G_showPropDetail2(v.key,item,nil,nil,self.layerNum,88,0,nil,-(self.layerNum-1)*20-4)
                end
            end
            posX = posX + 70
        end
        local posX = 20
        for k, v in pairs(FormatItem(acCfg.lvList[curShowIdx].gemReward,nil,true)) do
            local function callFun()
                if vo.r[curShowIdx][2] == 0 and vo.u == 1 and curLv >= curShowIdx then
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.yfqh then
                            acYfqhVoApi:updateData(sData.data.yfqh) 
                            FormatItem2(sData.data.yfqh.reward, true, true)
                            self:updateUI()
                        end
                    end
                    socketHelper:yfqh_reward(2,realSwitchSubTab)
                    return false
                else
                    return true
                end 
            end
            local item = G_addItem(bg2, self.layerNum, ccp(posX,G_getH(bg2)/2), iconW, v, {anchorCcp=ccp(0,0.5),isShowNum=true,callFun=callFun})
            if vo.r[curShowIdx][2] == 1 then
                G_addSp(bg2, ccp(posX+iconW/2,G_getH(bg2)/2), "ac_yfqh_gou.png", {anchorCcp=ccp(0.5,0.5)})
            end
            if vo.r[curShowIdx][2] == 0 and vo.u == 1 and curLv >= curShowIdx then
            else
                if v.type == "p" then
                    G_showPropDetail2(v.key,item,nil,nil,self.layerNum,88,0,nil,-(self.layerNum-1)*20-4)
                end
            end
            posX = posX + 70
        end
        local posX = 20
        for k, v in pairs(FormatItem(acCfg.lvList[curShowIdx].chargeReward,nil,true)) do
            local function callFun()
                if vo.r[curShowIdx][3] == 0 and vo.ch == 1 and curLv >= curShowIdx then
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.yfqh then
                            acYfqhVoApi:updateData(sData.data.yfqh) 
                            FormatItem2(sData.data.yfqh.reward, true, true)
                            self:updateUI()
                        end
                    end
                    socketHelper:yfqh_reward(3,realSwitchSubTab)
                    return false
                else
                    return true
                end 
            end
            local item = G_addItem(bg3, self.layerNum, ccp(posX,G_getH(bg3)/2), iconW, v, {anchorCcp=ccp(0,0.5),isShowNum=true,callFun=callFun})
            if vo.r[curShowIdx][3] == 1 then
                G_addSp(bg3, ccp(posX+iconW/2,G_getH(bg3)/2), "ac_yfqh_gou.png", {anchorCcp=ccp(0.5,0.5)})
            end
            if vo.r[curShowIdx][3] == 0 and vo.ch == 1 and curLv >= curShowIdx then
            else
                if v.type == "p" then
                    G_showPropDetail2(v.key,item,nil,nil,self.layerNum,88,0,nil,-(self.layerNum-1)*20-4)
                end
            end
            posX = posX + 70
        end
    end
end

function acYfqhTab1:tick()
    if self.tv then
        self:showSth2()
    end
end

function acYfqhTab1:getTvIdx()
    if self.tv then
        local idx = self.tvLen - math.max(math.floor(-self.tv:getRecordPoint().y/self.tvH),0)
        return idx 
    end
end

-- function acYfqhTab1:getTvPosByIdx(idx)
--     if self.tv then
--         return ccp(0,-(self.tvLen - idx) * self.tvH)
--     end
-- end

function acYfqhTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if acYfqhTab1:checkCanRefresh() == true then
                --在此刷新
                if self.tv then
                    local curLv = 0
                    for k, v in pairs(acCfg.lvList) do
                        if vo.exp >= v.exp then
                            curLv = v.lv
                        end
                    end
                    self.red0:setVisible(false)
                    self.red1:setVisible(false)
                    self.red2:setVisible(false)
                    if curLv > 0 and curLv <= #vo.r then
                        for i = 1, curLv, 1 do
                            if vo.r[i][1] == 0 then
                                self.red0:setVisible(true)
                            end
                            if(vo.u == 1 and vo.r[i][2] == 0) then
                                self.red1:setVisible(true)
                            end
                            if (vo.ch == 1 and vo.r[i][3] == 0) then
                                self.red2:setVisible(true)
                            end
                        end
                    end
                    if curLv > 18 then
                        curLv = 18
                    end
                    -- local recordPoint=self.tv:getRecordPoint()
                    self.wavePic:setOpacity(0)
                    self.tv:reloadData()
                    self:showSth1()
                    self:showSth2(true)
                    local temp = 0
                    for k, v in pairs(vo.r) do
                        if v[1] == 0 or (vo.u == 1 and v[2] == 0) or (vo.ch == 1 and v[3] == 0) then
                            temp = k - 1
                            break
                        end
                    end
                    local showLv = math.min(temp,curLv)
                    local tvPosY = math.min(G_SH-2700 + self.tvH * showLv,0)
                    self.tv:recoverToRecordPoint(ccp(0,tvPosY))
                end
            end
        end
    end
end

function acYfqhTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

-- 飘字的小动画
function acYfqhTab1:playNumEff(numTb,curPro,lv)
    if self.numEffLayer then
        do return end
    end
    local acCfg = acYfqhVoApi:getCfg()
    local showNum = SizeOfTable(numTb)
    local numSpTb = {}
    local curNum = curPro
    local curLv = lv

    local function clickRewardLayer()
        if self.numEffLayer then
            self.numEffLayer:removeFromParentAndCleanup(true)
            self.numEffLayer = nil
            self:updateUI()
        end
    end
    self.showRewardEndFlag = false
    self.numEffLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    self.numEffLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.numEffLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.numEffLayer:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    self.numEffLayer:setOpacity(0)
    self.numEffLayer:setTouchPriority(-998)
    self.bgLayer:addChild(self.numEffLayer, 100)

    for k, v in pairs(numTb) do
        local numBg = G_addScale9Sp(self.numEffLayer, ccp(290, G_SH-270), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(200, 40), {anchorCcp=ccp(0, 0.5), childNum=1, opacity=0})
        local valueSpY = G_getH(numBg)/2
        local numStr = getlocal("ac_nqct_lb8",{v})
        G_addLb(numBg, ccp(-60, valueSpY), numStr, 32, {anchorCcp=ccp(0, 0.5),fColor=ccc3(58, 32, 42)})--,fColor=ccc3(190, 173, 170)

        local numBg2 = G_addScale9Sp(self.numEffLayer, ccp(320, G_SH-270), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(200, 40), {anchorCcp=ccp(0, 0.5), childNum=1, opacity=0})

        if v > 1 then
            local scaleValue = 1.5
            local num = v
            local spPic = "ac_nqct_num_"
            local len = string.len(num)
            local xSp = G_addSp(numBg2, ccp(0,valueSpY), spPic.."10.png", {anchorCcp=ccp(0, 0.5)}) -- "x"
            local sx = xSp:getPositionX() + G_getW(xSp)
            for i=1,len do
                local picStr=spPic..string.sub(num, i, i)..".png"
                local sp2=G_addSp(numBg2, ccp(sx,valueSpY), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
                sx = sp2:getPositionX()+sp2:getContentSize().width*scaleValue
            end

            -- 暴击俩字
            G_addLb(numBg2, ccp(0, G_getH(numBg)), getlocal("sample_skill_name_103"), 16, {anchorCcp=ccp(0.5, 0), fColor=G_strongWarningColor})
        end

        numBg:setScale(1)
        numBg:setVisible(false)
        numBg2:setScale(0.5)
        numBg2:setVisible(false)
        table.insert(numSpTb, {sp = numBg, sp1 = numBg2, num = v})
    end

    local function numHandler()
        local vo=acYfqhVoApi:getAcVo()
        local delayTmp = 0
        local time1, time2, time3 = 0.13, 0.12, 0.3
        for k, v in pairs(numSpTb) do
            local acList1, acList2
            local numDelayTime = CCDelayTime:create(delayTmp)

            local iconScale1 = CCScaleTo:create(time1 + time2, 0.5)
            local delay = CCDelayTime:create(time3)
            local iconScale2 = CCScaleTo:create(time2, 1)
            local iconScale3 = CCScaleTo:create(time1, 1.5)
            local function clean1()
                if v.sp then
                    v.sp:removeFromParentAndCleanup(true)
                    v.sp = nil
                end
            end
            local function clean2()
                if v.sp1 then
                    v.sp1:removeFromParentAndCleanup(true)
                    v.sp1 = nil
                end
            end
            local function show()
                if self == nil or self.timerSpriteLv == nil then
                    return
                end

                -- curNum = curNum + v.num
                -- if curLv > 1 then
                --     curGoal = acCfg.lvList[curLv+1].exp - acCfg.lvList[curLv].exp
                -- else
                --     curGoal = acCfg.lvList[1].exp
                -- end
                -- local showPercentage = curNum/curGoal * 100
                -- local proLbStr = getlocal("ac_qgjz_lb15",{curNum,curGoal})
                -- if curNum >= curGoal and curLv ~= #acCfg.lvList - 1 then
                --     curNum = curNum - curGoal
                --     curLv = curLv + 1
                --     curGoal = acCfg.lvList[curLv+1].exp - acCfg.lvList[curLv].exp
                --     proLbStr = getlocal("ac_qgjz_lb15",{curNum,curGoal})
                --     self.proLb1:setString(getlocal("ac_tzjw_lv",{curLv+1}))
                -- elseif curNum >= curGoal and curLv == #acCfg.lvList - 1 then
                --     curNum = 1
                --     curGoal = 1
                --     proLbStr = getlocal("alien_tech_level_max_title")
                --     self.proLb1:setString(getlocal("alien_tech_level_max_title"))
                -- end
                -- self.proLb:setString(proLbStr)
                -- showPercentage = curNum/curGoal * 100
                -- self.timerSpriteLv:setPercentage(showPercentage)
                

                if v.sp then
                   v.sp:setVisible(true)
                end
            end
            local function show2()
                if v.sp1 then
                   v.sp1:setVisible(true)
                end
            end
            local showFunc = CCCallFunc:create(show)
            local showFunc2 = CCCallFunc:create(show2)
            local cleanFunc = CCCallFunc:create(clean1)
            local cleanFunc2 = CCCallFunc:create(clean2)

            acList1 = {numDelayTime, showFunc, iconScale1, delay, cleanFunc}
            acList2 = {numDelayTime, showFunc2, iconScale3, iconScale2, delay, cleanFunc2}
            if k == showNum then
                local function iconShowHandler()
                    self.showRewardEndFlag = true
                    clickRewardLayer()
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList2, iconShowFunc)
            end
            local iconSeq = G_getActionSequence(acList1)
            v.sp:runAction(iconSeq)

            local iconSeq2 = G_getActionSequence(acList2)
            v.sp1:runAction(iconSeq2)

            delayTmp = delayTmp + (time1 + time2) + time3
        end
    end
    local numFunc = CCCallFunc:create(numHandler)
    local numSeq = G_getActionSequence({numFunc})
    self.numEffLayer:runAction(numSeq)
end

function acYfqhTab1:playShipEff(n)
    if self.appear > 1 then
        local wave = G_addOneEff(self.bgLayer, ccp(174, G_SH - 262.5), 11, "ac_yfqh_eff_jj_",{isOne = true,childNum=999,anchorCcp=ccp(0.5,0.5),scale=1,delay=0.1,isblend=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    else
        local playType = 1
        if n < 10 then
            playType = 1
        elseif n < 100 then
            playType = 2
        else
            playType = 3
        end
        local moveTime = 3
        if playType == 2 then
            moveTime = 5
        elseif playType == 3 then
            moveTime = 7
        end
        if self.shipPic and tolua.cast(self.shipPic,"CCSprite") and self.wavePic then
            local function start()
                self.wavePic:setOpacity(255)
                self.wavePic:setPosition(ccp(0,0))
            end
            local function endx()
                self.wavePic:setOpacity(0)
                self.wavePic:setPosition(ccp(9999,9999))
            end
            --水浪 水面0.6秒渐显渐隐 船下移25px,缩放0.8到1,0.6秒渐隐
            local wave = G_addOneEff(self.shipPic, ccp(G_getW(self.shipPic)/2, 10), 13, "ac_yfqh_wave",{childNum=999,anchorCcp=ccp(0.5,0.5),scale=0.8125,opacity=0,delay=0.1,isblend=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})

            local scaleToShip1 = CCScaleTo:create(moveTime, 1)
            local moveByShip1 = CCMoveBy:create(moveTime,CCPointMake(0,-25))
            local fadeToShip1 = CCFadeTo:create(0.6,0)
            local delayShip1 = CCDelayTime:create(moveTime-0.6)
            local moveByShip2 = CCMoveBy:create(0,CCPointMake(0,25))
            local scaleToShip2 = CCScaleTo:create(0, 0.8)
            local fadeToShip2 = CCFadeTo:create(0.6,255)

            local acArrShip1=CCArray:create()
            acArrShip1:addObject(scaleToShip1)
            local acArrShip2=CCArray:create()
            acArrShip2:addObject(moveByShip1)
            local acArrShip3=CCArray:create()
            acArrShip3:addObject(delayShip1)
            acArrShip3:addObject(fadeToShip1)
            acArrShip3:addObject(moveByShip2)
            acArrShip3:addObject(scaleToShip2)
            acArrShip3:addObject(fadeToShip2)
            local seqShip1 = CCSequence:create(acArrShip1)
            local seqShip2 = CCSequence:create(acArrShip2)
            local seqShip3 = CCSequence:create(acArrShip3)
            self.shipPic:runAction(seqShip1)
            self.shipPic:runAction(seqShip2)
            self.shipPic:runAction(seqShip3)

            local callFuncStart=CCCallFunc:create(start)
            local fadeToWave1 = CCFadeTo:create(0.6,255)
            local delayWave1 = CCDelayTime:create(moveTime-1.2)
            local fadeToWave2 = CCFadeTo:create(0.6,0)
            local callFuncEnd=CCCallFunc:create(endx)
            local acArrWave1 = CCArray:create()
            acArrWave1:addObject(callFuncStart)
            acArrWave1:addObject(fadeToWave1)
            acArrWave1:addObject(delayWave1)
            acArrWave1:addObject(fadeToWave2)
            acArrWave1:addObject(callFuncEnd)
            local seqWave1 = CCSequence:create(acArrWave1)
            wave:runAction(seqWave1)

        end
    end
end 
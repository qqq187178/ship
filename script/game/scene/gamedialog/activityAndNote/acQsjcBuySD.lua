
-- 活动球赛竞猜 礼包购买
acQsjcBuySD=newSmallDialog:new()

function acQsjcBuySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acJtzdy/acJtzdyImage")
    return nc
end

function acQsjcBuySD:dispose()
    G_rp("public/acJtzdy/acJtzdyImage")
end

function acQsjcBuySD:initOtherParams(params)
    
end

function acQsjcBuySD:initContent()
    self.bgLayer:setVisible(false)
    self.selectId = 1
    -- left
    local leftBg = G_addSp(self.dialogLayer, ccp(G_SW*0.5, G_SH*0.5), "acSjbtq_bkgRight.png", {anchorCcp=ccp(0.5, 0.5), chilNum=1, opacity=100} )
    G_addSp(leftBg, ccp(G_SW-30, 336), "acSjbtq_changeBtn.png", {anchorCcp=ccp(0.5,0.5), opacity=100})
    G_addSp(leftBg, ccp(0,0), "acSjbtq_bkgLeft.png", {anchorCcp=ccp(0,0), chilNum=1} )
    G_addWrapLb(leftBg, ccp(280, 260), getlocal("ac_qsjc_tqk_desc1"), 20, 300, {anchorCcp=ccp(0, 0.5),lbType="center"})


    local rdCfg=acSjbqdVoApi:getAcVo().acCfg.giftList
    local leftCfg = rdCfg[1]
    G_addLb(leftBg, ccp(150, 160), getlocal("ac_qsjc_tqk_name1"), 20, {anchorCcp=ccp(0.5, 0.5)})
    G_addItem(leftBg, self.layerNum, ccp(150, 100), 80, FormatItem(leftCfg.dailyR)[1], {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, touchNum=4})
    local lb2 = G_addLb(leftBg, ccp(G_SW-150, 160), getlocal("ac_qsjc_tqk_name2"), 20, {anchorCcp=ccp(0.5, 0.5)})
    G_addItem(leftBg, self.layerNum, ccp(G_SW-150, 100), 80, FormatItem(leftCfg.extraR)[1], {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, touchNum=4})
    -- local lrd=FormatItem(leftCfg.extraR)[1]
    -- if lrd then
    --     lb2:setPositionX(G_SW-205)
    --     G_addItem(leftBg, self.layerNum, ccp(G_SW-260, 100), 80, lrd, {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, touchNum=4})
    -- end

    local payIdx=G_isGermony() and leftCfg.chargeGEM or leftCfg.chargeCN
    local payStr=G_getMoneyName2(payIdx)
    local function buyLeftFun()
        local parStr=(zgmatchCfg.sjbqd+payIdx-1).."_"..self.selectId
        print("ldsjlfjdslfjdslfj", parStr)
        if G_curPlatName()=="0" then 
            -- ------- 直购测试接口 --------
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.sjbqd then
                    acSjbqdVoApi:updateData(sData.data.sjbqd)
                    self:close()
                end
            end
            socketHelper:sjbVIPBuyTest(realSwitchSubTab, parStr)
            ----- 直购测试接口 --------
        else
            if G_isZhCN() == false then
                G_goZeroPay(payIdx,parStr,self.layerNum)
                self:close()
            else
                vipVoApi:gotoRecharge_forZeroPay(payIdx, parStr)
                self:close()
            end
        end
    end

    local function drawFun()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end

            if ret==true and sData.data.sjbqd then
                acSjbqdVoApi:updateData(sData.data.sjbqd)
                self:close()
            end
        end
        socketHelper:sjbqd_receive(realSwitchSubTab, 2)
    end


    -- right
    local rightBg = G_addSp(self.dialogLayer, ccp(G_SW*0.5, G_SH*0.5), "acSjbtq_bkgLeft.png", {anchorCcp=ccp(0.5, 0.5), chilNum=1, opacity=100} )
    G_addSp(rightBg, ccp(30, 336), "acSjbtq_changeBtn.png", {anchorCcp=ccp(0.5,0.5), opacity=100})
    G_addSp(rightBg, ccp(0,0), "acSjbtq_bkgRight.png", {anchorCcp=ccp(0,0), chilNum=1} )
    G_addWrapLb(rightBg, ccp(50, 280), getlocal("ac_qsjc_tqk_desc2"), 20, 300, {anchorCcp=ccp(0, 0.5),lbType="center"})
    rightBg:setVisible(false)
    rightBg:setPosition(9999, G_SH*0.5)

    local rightCfg = rdCfg[2]
    G_addLb(rightBg, ccp(150, 160), getlocal("ac_qsjc_tqk_name1"), 20, {anchorCcp=ccp(0.5, 0.5)})
    G_addItem(rightBg, self.layerNum, ccp(150, 100), 80, FormatItem(rightCfg.dailyR)[1], {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, touchNum=4})
    G_addLb(rightBg, ccp(G_SW-150, 160), getlocal("ac_qsjc_tqk_name3"), 20, {anchorCcp=ccp(0.5, 0.5)})
    G_addItem(rightBg, self.layerNum, ccp(G_SW-150, 100), 80, FormatItem(rightCfg.getR)[1], {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, touchNum=4})
    -- local rrd=FormatItem(rightCfg.getR)[2]
    -- if rrd then
    --     G_addItem(rightBg, self.layerNum, ccp(G_SW-260, 100), 80, rrd, {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, touchNum=4})
    -- end

    -- tab btn
    local function leftClkFun()
        self.selectId=1
        leftBg:setVisible(true)
        leftBg:setPosition(G_SW*0.5, G_SH*0.5)
        rightBg:setVisible(false)
        rightBg:setPosition(9999, G_SH*0.5)
    end
    local function rightClkFun()
        self.selectId=2
        leftBg:setVisible(false)
        leftBg:setPosition(9999, G_SH*0.5)
        rightBg:setVisible(true)
        rightBg:setPosition(G_SW*0.5, G_SH*0.5)
    end
    local leftPageBtn=G_addBtn(leftBg, self.layerNum, ccp(30, 336), "", "acSjbtq_changeBtn.png", "acSjbtq_changeBtn.png", rightClkFun, {anchorCcp=ccp(0.5,0.5)})

    local rightPageBtn=G_addBtn(rightBg, self.layerNum, ccp(G_SW-30, 336), "", "acSjbtq_changeBtn.png", "acSjbtq_changeBtn.png", leftClkFun, {anchorCcp=ccp(0.5,0.5)})

    
    local zg = acSjbqdVoApi:getAcVo().zg or {}
    local buyId1 = zg[1]
    local buyId2 = zg[2]
    if (buyId1 and buyId1==1) or (buyId2 and buyId2==1) then
        G_addBtn(leftBg, self.layerNum, ccp(G_SW*0.5, 0), getlocal("serverwarteam_activated"), "acSjbtq_btnGray.png", "acSjbtq_btnGray.png", function()end, {anchorCcp=ccp(0.5, 0.5)})
    else
        G_addBtn(leftBg, self.layerNum, ccp(G_SW*0.5, 0), payStr, "acSjbtq_btnOrange.png", "acSjbtq_btnOrange.png", buyLeftFun, {anchorCcp=ccp(0.5, 0.5)})
    end

    local rList = acSjbqdVoApi:getAcVo().r
    if (buyId1 and buyId1==2) or (buyId2 and buyId2==2) then
        if rList and rList[1]==2 then
            G_addBtn(rightBg, self.layerNum, ccp(G_SW*0.5, 0), getlocal("serverwarteam_activated"), "acSjbtq_btnGray.png", "acSjbtq_btnGray.png", function()end, {anchorCcp=ccp(0.5, 0.5)})
        else
            G_addBtn(rightBg, self.layerNum, ccp(G_SW*0.5, 0), getlocal("daily_scene_get"), "acSjbtq_btnGreen.png", "acSjbtq_btnGreen.png", drawFun, {anchorCcp=ccp(0.5, 0.5)})
        end
    else
        G_addBtn(rightBg, self.layerNum, ccp(G_SW*0.5, 0), payStr, "acSjbtq_btnOrange.png", "acSjbtq_btnOrange.png", buyLeftFun, {anchorCcp=ccp(0.5, 0.5)})
    end
    
end




acFkndSelectBLSD=newSmallDialog:new()

function acFkndSelectBLSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acFkndSelectBLSD:dispose()

end

function acFkndSelectBLSD:initOtherParams(params)
    -- if params and params.selectCallBack then
    --     self.selectCallBack = params.selectCallBack
    -- end
end

function acFkndSelectBLSD:buyItem()
    local vo = acFkndVoApi:getAcVo()
    local cfg = vo.acCfg

    local function callFun()
        local vo = acFkndVoApi:getAcVo()
        self.itemNumLb:setString(vo.p1)
    end

    require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
    local td = acFhjtbGetDiceSD:new()
    local params = {layerNum = self.layerNum, titleStr = getlocal("tactical_getWay"), buyCallFun=callFun, width = 540, height = 500, dataTb={acType="fknd", wayTb=cfg.getActive}}
    td:init(params)
end

function acFkndSelectBLSD:initContent(layer)
	self.closeBtn:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.blackTouchCloseBg:setOpacity(255)
    G_addScale9Sp(self.contentBg, ccp(0, 0), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=0, opacity=160} )

    local vo = acFkndVoApi:getAcVo()
    local titleSp = G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH-200), "acFknd_blBkg.png", {anchorCcp=ccp(0.5,0.5)})
    self.titleLb = G_addWrapLb(titleSp, ccp(60,55), getlocal("acFknd_selectBL_lb1"), G_getLS(36,20), self.conW-120, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", fColor=ccc3(254,255,217)})

    local lbBkg = G_addSp(self.contentBg, ccp(30, self.conH - 60), "acFknd_goldLbBkg.png", {anchorCcp=ccp(0,0.5), childNum=1})
    G_addSp(lbBkg, ccp(0, G_getH(lbBkg)*0.5), "acFknd_gold.png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale=0.4})
    self.itemNumLb = G_addLb(lbBkg, ccp(60, G_getH(lbBkg)*0.5), vo.p1, 20, {anchorCcp=ccp(0.5,0.5)})
    G_addSp(lbBkg, ccp(G_getW(lbBkg)+5, G_getH(lbBkg)*0.5), "newUI_plusBtn.png", {anchorCcp=ccp(0,0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=function() self:buyItem() end})

    local function resetFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local vo = acFkndVoApi:getAcVo()
        local costNum =FormatItem(vo.acCfg.resetCost)[1].num
        if vo.p1<costNum then
            self:buyItem()
            return
        end

        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fknd then
                acFkndVoApi:updateData(sData.data.fknd)
                acFkndVoApi:setReportTb(sData.data.report)
                self:refresBl()
                G_dadian2("ac_fknd_resetBl", 1)
                self.itemNumLb:setString(vo.p1)
            end
        end
        socketHelper:fknd_refrate(requestCallBack)
    end

    local function sureFun()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fknd then
                acFkndVoApi:updateData(sData.data.fknd)
                acFkndVoApi:setReportTb({})
                self:closeNew()
            end
        end
        socketHelper:fknd_begin(requestCallBack)
    end
    local sy = self.conH-750
    self.okBtn=G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.3, sy), getlocal("confirm"), "newUI_btn5.png","newUI_btn5.png", function() sureFun() end, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    self.selectBtn=G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.7, sy), getlocal("acFknd_selectBL_btn"), "newUI_btn4.png","newUI_btn4.png", resetFun, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    local costNum =FormatItem(vo.acCfg.resetCost)[1].num
    local gemIcon=G_addSp(self.contentBg, ccp(self.conW*0.7-30, sy+40), "acFknd_gold.png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale=0.4})
    local gemLb=G_addLb(self.contentBg, ccp(self.conW*0.7, sy+40), costNum, 22, {anchorCcp=ccp(0,0.5), childNum=2})
    -- if vo.p1<costNum then
    --     gemLb:setColor(G_ColorRed)
    -- end
    local cfg = acFkndVoApi:getCfg()
    G_addWrapLb(self.contentBg, ccp(15, sy-80), getlocal("acFknd_selectBL_lb3", {cfg.showRate*100}), G_getLS(20,16), self.conW-30, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", fColor=ccc3(227,139,105)})

    self:refresBl()
end

function acFkndSelectBLSD:showEffect()
    if self.contentPanel and tolua.cast(self.contentPanel, "CCNode") then
        self.contentPanel:removeAllChildrenWithCleanup(true)
        self.contentPanel = nil
    end
    self.contentPanel = CCNode:create()
    self.contentBg:addChild(self.contentPanel)

    local vo = acFkndVoApi:getAcVo()
    local qSp = G_addSp(self.contentPanel, ccp(self.conW*0.5, self.conH*0.5), "acFknd_egg_all.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    qSp:setOpacity(0)
    local mx,my = G_getW(qSp)*0.5, G_getH(qSp)*0.5

    local playTb={1,2,3,4,5,6,6}
    G_addOneEff(qSp, ccp(mx,my), 7, "acFknd_eff_down", {delay = 0.1, childNum=10, startIdx = 1,isOne = true, isblend=false, playTb=playTb})
    local playTb={1,2,3,4,5,6,12}
    G_addOneEff(qSp, ccp(mx,my), 7, "acFknd_eff_up", {delay = 0.1, childNum=12, startIdx = 1,isOne = true, isblend=false, playTb=playTb})
    E_dealyFun(self.contentPanel, 0.4, function()
        G_addOneEff(qSp, ccp(mx,my), 10, "acFknd_eff_bigBoom", {delay = 0.1, childNum=16, startIdx = 1,isOne = true, isblend=false})
    end)
    E_dealyFun(self.contentPanel, 0.6, function()
        local diSp = G_addSp(qSp, ccp(mx,my), "acFknd_egg_down2.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addSp(qSp, ccp(mx,my+5), "acFknd_bl"..vo.selectBlIdx..".png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1.6})
        local diSp2 = G_addSp(qSp, ccp(mx,my), "acFknd_egg_down1.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
        local gaiSp = G_addSp(qSp, ccp(mx,my), "acFknd_eff_up12.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
        E_moveTo(gaiSp, ccp(mx,my+15), 0.2)
        E_fadeOut(gaiSp, 0.2)
    end)
    E_dealyFun(self.contentPanel, 1.2, function()  
        self:showContent()
    end)
end

function acFkndSelectBLSD:showContent()
    local vo = acFkndVoApi:getAcVo()
    self.titleLb:setString(getlocal("acFknd_selectBL_lb2", {vo.selectBlIdx}))
    self.okBtn:setEnabled(true)
    self.selectBtn:setEnabled(true)
end

function acFkndSelectBLSD:refresBl()
    self.okBtn:setEnabled(false)
    self.selectBtn:setEnabled(false)
    local vo = acFkndVoApi:getAcVo()
    self.titleLb:setString(getlocal("acFknd_selectBL_lb1"))

    self:showEffect()
end



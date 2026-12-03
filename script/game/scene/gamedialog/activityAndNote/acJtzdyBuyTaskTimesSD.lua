
-- 军团总动员 购买次数
acJtzdyBuyTaskTimesSD=newSmallDialog:new()

function acJtzdyBuyTaskTimesSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJtzdyBuyTaskTimesSD:dispose()

end

function acJtzdyBuyTaskTimesSD:initOtherParams(params)
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function acJtzdyBuyTaskTimesSD:initContent()

    local isFree = acJtzdyVoApi:getBuyTimesCost() <= 0

    local mainBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH), "newUI_bkg6.png", CCRect(13,13,2,2), CCSizeMake(self.conW-12,170), {anchorCcp=ccp(0.5,1), childNum=1})

    local costGems = acJtzdyVoApi:getBuyTimesCost()
    G_addWrapLb(mainBg, ccp(G_getW(mainBg)/2,G_getH(mainBg)/2), getlocal("ac_jtzdy_taskPrompt1",{acJtzdyVoApi:getBuyFreeTimes()}), G_getLS(22,18), 400, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=2})
    G_addWrapLb(mainBg, ccp(G_getW(mainBg)/2,-5), getlocal("ac_jtzdy_todayBuyTimesPrompt",{acJtzdyVoApi:getBuyTimes(),acJtzdyVoApi:getCfg("buyLimit")}), G_getLS(20,16), 400, {fColor=G_weakWarningColor,anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",childNum=2})

    local function clickHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if acJtzdyVoApi:getBuyTimes() >= acJtzdyVoApi:getCfg("buyLimit") then
            G_showTipsDialog(getlocal("medal_fuben_noCanBuy"))
            do return end
        end
        local costGems = acJtzdyVoApi:getBuyTimesCost()
        local function buyHandler()
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    G_showTipsDialog(getlocal("ac_jtzdy_taskPrompt3"))
                    acJtzdyVoApi:updateSpecialData(sData.data.jtzdy)
                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                    local cb = self.operateCallBack
                    if cb then
                        cb()
                    end
                    self:close()
                end
            end
            socketHelper:acJtzdy_buyTaskTimes(requestCallBack,costGems)
        end
        if costGems <= 0 then
            buyHandler()
        else
            if costGems>playerVoApi:getGems() then
                GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+2,costGems)
            else
                buyHandler()
            end
        end
    end
    local btnStr = isFree == true and getlocal("daily_lotto_tip_2") or getlocal("buy")
    local btnPic = isFree == true and "newUI_btn6.png" or "newUI_btn4.png"
    local buyItem = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2,40), btnStr, btnPic, btnPic, clickHandler, {anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})

    if isFree == false then
        local costItemSp = G_addSp(buyItem, ccp(G_getW(buyItem)/2-5,G_getH(buyItem)+15), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=3})
        costItemSp:setScale(40/costItemSp:getContentSize().height)
        local costPropNumLb = G_addLb(buyItem, ccp(G_getW(buyItem)/2,G_getPy(costItemSp)), acJtzdyVoApi:getBuyTimesCost(), G_t5, {anchorCcp=ccp(0,0.5), childNum=3})
    end
end





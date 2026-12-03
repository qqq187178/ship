
-- 组件拓展 加装增幅器
zjtzJZSD=newSmallDialog:new()

function zjtzJZSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/infoStation")
    return nc
end

function zjtzJZSD:dispose()
    G_rp("public/infoStation")
end

function zjtzJZSD:initOtherParams(params)
    self.sIdx = params.sIdx
    self.refreshFun = params.refreshFun
end

function zjtzJZSD:initContent()
    local iconBkg=G_addSp(self.bgLayer, ccp(self.conW*0.5, self.conH), "infoStation_bkg3.png", {anchorCcp=ccp(0.5,1), opacity=155}) 

    local curInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)
    local hid = curInfo:getZjtzTb()[self.oldIdx]
    self.newId = hid==1 and 2 or 1

    local sy = self.conH-20
    G_addWrapLb(self.bgLayer, ccp(self.conW*0.5, sy), getlocal("zjtz_make_panel_desc"), 20, self.conW-30, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=G_ColorEquipOrange})
    sy = sy - 80
    local iconSp = G_addSp(self.bgLayer, ccp(self.conW*0.5, sy), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0.5,0.5)})
    G_addSp(iconSp, G_getC(iconSp), "zjtz_wh.png", {anchorCcp=ccp(0.5,0.5), childNum = 4})
    G_addSp(iconSp, ccp(G_getW(iconSp)*0.5, 0), "zjtz_arrow_down2.png", {anchorCcp=ccp(0.5,1), childNum = 4})

    local function selectFun(a,b,tag)
        self:showChangePanel(tag)
    end
    local blackBg=G_addScale9Sp(self.bgLayer, ccp(self.conW*0.5, self.conH-G_getH(iconBkg)+35), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.conW-20,160), {anchorCcp=ccp(0.5, 1), chilNum=1} )
    for i=1,6 do
        local zfqPic = tacticalVoApi:getZfqPic(i)
        local sx = 30 + 45*0.5 + 90 * (i-1)
        local sy = G_getH(blackBg) * 0.5
        local iconSp = G_addSp(blackBg, ccp(sx, sy), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0.5,0.5), scale=0.7, layerNum=self.layerNum, touchNum=3, callFun=selectFun, tag=i})
        G_addSp(iconSp, G_getC(iconSp), zfqPic, {anchorCcp=ccp(0.5,0.5), childNum = 4})
    end

    self:updateBottom()
end

function zjtzJZSD:updateBottom()
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition( 0, 0 )
    self.bgLayer:addChild(self.panel)

    local curInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)
    local hid = curInfo:getZjtzTb()[self.oldIdx]
    local hxTb = curInfo:getZjtzTb()
    local hasNum = tacticalVoApi:getPropNumByType(FormatItem(componentUpCfg.produceprop)[1].key)
    local costNum = componentUpCfg.Amplifier[self.sIdx].cost[#hxTb+1]
    local costItem = FormatItem(componentUpCfg.produceprop)[1]
    local icon = G_addItem(self.panel, self.layerNum, ccp(0, 100), 40, costItem, {anchorCcp=ccp(0,0.5), touchNum=3, isNoBg=true})
    local numLb = G_addLb(self.panel, ccp(0, 100), hasNum.."/"..costNum, 20, {anchorCcp=ccp(0,0.5), fColor=costNum>hasNum and G_ColorRed})

    local sx = (self.conW - 40 - G_getW(numLb))*0.5
    icon:setPositionX(sx)
    numLb:setPositionX(sx+40)

    local function sureFun()
        if self.refreshFun then
            self.refreshFun()
        end
        self:close()
    end
    local btn = G_addBtn(self.panel, self.layerNum, ccp(self.conW*0.5, 32), getlocal("zjtz_make_panel_btn"), "newUI_btn4.png","newUI_btn4.png", sureFun, {anchorCcp=ccp(0.5,0)})
    btn:setEnabled(costNum<=hasNum)
end

function zjtzJZSD:showChangePanel(hid)
    local function closePanelFun()
        if self.changeMaskPanel then
            self.changeMaskPanel:removeFromParentAndCleanup(true)
            self.changeMaskPanel = nil
        end
    end
    closePanelFun()
    local curInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)
    local curLv = curInfo:getZjtzLv()
    local hxTb = curInfo:getZjtzTb()

    self.changeMaskPanel=G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=0, childNum=99, callFun=closePanelFun, layerNum=self.layerNum+1} )
    local bkgSp = G_addSp(self.changeMaskPanel, ccp(self.conW*0.5, 280), "zjtz_panel_bkg.png", {anchorCcp=ccp(0.5,0)})
    local zfqCfg = componentUpCfg.Amplifiertype[ hid ]
    local zfqPic = tacticalVoApi:getZfqPic(hid)

    local itemBkg = G_addSp(bkgSp, ccp(20, G_getH(bkgSp)-50), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0,0.5), scale=0.7})
    G_addSp(itemBkg, G_getC(itemBkg), zfqPic, {anchorCcp=ccp(0.5,0.5)})
    local nameLb = G_addWrapLb(bkgSp, ccp(100, G_getPy(itemBkg)), getlocal("tactical_zjtz_xp_name"..hid), G_getLS(20,16), 150, {anchorCcp=ccp(0,0.5), childNum=2})

    local isDown = true
    local hasNum = 0
    local curDNum = 1
    for k,v in pairs(hxTb) do
        if v==hid then
            hasNum = hasNum + 1
            if k==hid then
                curDNum = hasNum
            end
        end
    end
    curDNum = curDNum + 1
    if componentUpCfg.Proportion[curDNum]<1 then
        G_addSp(bkgSp, ccp(100+G_getW(nameLb), G_getPy(nameLb)), "zjtz_arrow_down.png", {anchorCcp=ccp(0,0.5)})
    end

    local attNameStr = zfqCfg.attribute
    local sttNum = math.min(zfqCfg.initial+zfqCfg.increase*curLv, zfqCfg.maxnum) * componentUpCfg.Proportion[curDNum]
    local maxNum = 0
    if attNameStr=="first" or attNameStr=="troopsAdd" or attNameStr=="arp" or attNameStr=="armor" then --先手值和带兵量不是百分比
        maxNum=(zfqCfg.maxnum or 0)
    else
        maxNum=((zfqCfg.maxnum or 0)*100)
    end

    local sxStr = getlocal("property_"..attNameStr)..zjtzVoApi:getEffectValueStr(attNameStr, sttNum, nil, nil, 6)
    local dqLb = G_addLb(bkgSp, ccp(20,110), getlocal("zjtz_dq"), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2,})
    G_addWrapLb(bkgSp, ccp(20+G_getW(dqLb),110),sxStr,G_getLS(20,16), 260, {anchorCcp=ccp(0,0.5), childNum=2,fColor=G_ColorGreenNew, lbType="left"})

    G_addLb(bkgSp, ccp(20,65), getlocal("zjtz_bsDesc1", {zfqCfg.increase*curLv*100}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2,})

    G_addLb(bkgSp, ccp(20,35), getlocal("zjtz_bsDesc2", {(1-componentUpCfg.Proportion[curDNum])*100}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2,})
end

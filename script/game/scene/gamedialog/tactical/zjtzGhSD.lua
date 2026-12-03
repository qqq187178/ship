
-- 组件拓展 更换种类
zjtzGhSD=newSmallDialog:new()

function zjtzGhSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/infoStation")
    return nc
end

function zjtzGhSD:dispose()
    G_rp("public/infoStation")
end

function zjtzGhSD:initOtherParams(params)
    self.sIdx = params.sIdx
    self.oldIdx = params.oldIdx
    self.refreshFun = params.refreshFun
end

function zjtzGhSD:initContent()
    local iconBkg=G_addSp(self.bgLayer, ccp(self.conW*0.5, self.conH), "infoStation_bkg3.png", {anchorCcp=ccp(0.5,1), opacity=155}) 

    local curInfo = tacticalVoApi:getTacticalVoByPos(self.sIdx)
    local hid = curInfo:getZjtzTb()[self.oldIdx]
    self.newId = hid==1 and 2 or 1

    local sy = self.conH-30
    G_addWrapLb(self.bgLayer, ccp(self.conW*0.5, sy), getlocal("zjtz_ghzl_desc"), 20, self.conW-30, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=G_ColorEquipOrange})
    sy = sy - 88
    local iconSp = G_addSp(self.bgLayer, ccp(self.conW*0.5, sy), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0.5,0.5)})
    -- G_addSp(iconSp, G_getC(iconSp), "zjtz_wh.png", {anchorCcp=ccp(0.5,0.5), childNum = 4})
    local zfqPic = tacticalVoApi:getZfqPic(hid)
    G_addSp(iconSp, G_getC(iconSp), zfqPic, {anchorCcp=ccp(0.5,0.5)})

    local function selectFun(a,b,tag)
        if tag==hid then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("zjtz_tips_sameColor",{unlockQuality}),30)
            return
        end
        self.newId = tag
        local sx = 30 + 45*0.5 + 90 * (tag-1)
        self.selectSp:setPositionX(sx)
        self:updateBottom()
    end
    local blackBg=G_addScale9Sp(self.bgLayer, ccp(self.conW*0.5, self.conH-G_getH(iconBkg)+56), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.conW-20,160), {anchorCcp=ccp(0.5, 1), chilNum=1} )
    for i=1,6 do
        local zfqPic = tacticalVoApi:getZfqPic(i)
        local sx = 30 + 45*0.5 + 90 * (i-1)
        local sy = G_getH(blackBg) * 0.5
        local iconSp = G_addSp(blackBg, ccp(sx, sy), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0.5,0.5), scale=0.7, layerNum=self.layerNum, touchNum=3, callFun=selectFun, tag=i})
        G_addSp(iconSp, G_getC(iconSp), zfqPic, {anchorCcp=ccp(0.5,0.5), childNum = 4})
        if i==self.newId then
            self.selectSp = G_addSp(blackBg, ccp(sx, sy), "zjtz_xp_select.png", {anchorCcp=ccp(0.5,0.5), childNum = 5})
        end
    end

    self:updateBottom()
end

function zjtzGhSD:updateBottom()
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

    local costNum1 = componentUpCfg.convert[1]
    local costItem1 = FormatItem(componentUpCfg["convert"..hid])[1]
    local hasNum1 = tacticalVoApi:getPropNumByType(costItem1.key)
    local icon1 = G_addItem(self.panel, self.layerNum, ccp(0, 100), 40, costItem1, {anchorCcp=ccp(0,0.5), touchNum=3, isNoBg=true})
    local numLb1 = G_addLb(self.panel, ccp(0, 100), hasNum1.."/"..costNum1, 20, {anchorCcp=ccp(0,0.5), fColor=costNum1>hasNum1 and G_ColorRed})

    local costNum2 = componentUpCfg.convert[2]
    local costItem2 = FormatItem(componentUpCfg["convert"..self.newId])[1]
    local hasNum2 = tacticalVoApi:getPropNumByType(costItem2.key)
    local icon2 = G_addItem(self.panel, self.layerNum, ccp(0, 100), 40, costItem2, {anchorCcp=ccp(0,0.5), touchNum=3, isNoBg=true})
    local numLb2 = G_addLb(self.panel, ccp(0, 100), hasNum2.."/"..costNum2, 20, {anchorCcp=ccp(0,0.5), fColor=costNum2>hasNum2 and G_ColorRed})

    local sx = (self.conW - 40 - G_getW(numLb1) - 40 - G_getW(numLb2) - 20)*0.5
    icon1:setPositionX(sx)
    numLb1:setPositionX(sx+40)
    icon2:setPositionX(sx+40+G_getW(numLb1)+20)
    numLb2:setPositionX(sx+40+G_getW(numLb1)+20+40)

    local function sureFun()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("zjtz_ghzl_success",{unlockQuality}),30)
                if self.refreshFun then
                    self.refreshFun()
                end
                self:close()
            end
        end
        socketHelper:component_changeamp(self.sIdx, self.newId, self.oldIdx, requestCallBack)
    end
    local btn = G_addBtn(self.panel, self.layerNum, ccp(self.conW*0.5, 32), getlocal("zjtz_ghzl"), "newUI_btn4.png","newUI_btn4.png", sureFun, {anchorCcp=ccp(0.5,0)})
    btn:setEnabled(costNum1<=hasNum1 and costNum2<=hasNum2)
end

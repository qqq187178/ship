-- 回收特遣队 特权展示的弹板
acHstqdPrivilegeSD=newSmallDialog:new()

function acHstqdPrivilegeSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.showEffFlag = 0

	return nc
end

function acHstqdPrivilegeSD:initContent()
    self.confirmCallBack = self.dataTb.confirmFun
    -- 底下的背景
    G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=1})
    -- 顶上的一行描述
    self.topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight - 50), getlocal("ac_hstqd_lbPrivilegeUnlockDesc"), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=2})
    self:refreshMainInfo()
end

function acHstqdPrivilegeSD:refreshMainInfo()
    if self.contentBg and tolua.cast(self.contentBg, "LuaCCScale9Sprite") then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    local unloclFlagTb = acHstqdVoApi:getPriUnlockTb()
    local bgW = self.dialogWidth
    local bgY = 80
    local bgH = self.topDescLb:getPositionY() - G_getH(self.topDescLb) - 5 - bgY
    local contentBg = G_addScale9Sp(self.bgLayer, ccp(0, bgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, bgH), {anchorCcp=ccp(0, 0), childNum=1, opacity=0})
    self.contentBg = contentBg

    local subBgY = 0
    local curChargeSch = acHstqdVoApi:getMaxChargeValue()
    local drawPropInfo = acHstqdVoApi:getDrawPropInfo()
    local btnY = 45

    local function btnTouch(tag, object)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local needTb = acHstqdVoApi:getAcCfg("opennum")
        local unlockCondition
        if tag == 1 then -- 一档特权
            unlockCondition = needTb[2]
        elseif tag == 2 then -- 二档特权
            unlockCondition = needTb[3]
        end

        if curChargeSch < unlockCondition then
            G_showTipsDialog(getlocal("ac_hstqd_tipsUnlockCondition", {curChargeSch, unlockCondition})) 
            do return end
        end

        local function reqCallFunc()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshMainInfo()
                G_showTipsDialog(getlocal("td_lb21"))
                self.showEffFlag = tag
            end
        end
        acHstqdVoApi:unlockPri(reqCallFunc, tag)
    end

    local originMaxStep = acHstqdVoApi:getAcCfg("originMaxstep")
    local iconW = 50
    local iconX = 20
    local lbX = iconX + iconW + 10
    -- 特权一
    local needValue1 = acHstqdVoApi:getAcCfg("opennum")[2]
    local leftBg = G_addSp(contentBg, ccp(10, subBgY), "ac_hstqd_bgL.png", {anchorCcp=ccp(0, 0), childNum=1})
    local subBgWL = G_getW(leftBg)
    local subBgHL = G_getH(leftBg)
    local lbWL = subBgWL - lbX - 10
    -- 解锁条件
    local lDescBg = G_addSp(leftBg, ccp(3, 183), "ac_hstqd_titleL.png", {anchorCcp=ccp(0, 0), childNum=1})
    local lDescLb = G_addWrapLb(lDescBg, ccp(15, G_getH(lDescBg)/2), getlocal("ac_hstqd_lbUnlockCondition", {math.min(needValue1, curChargeSch), needValue1}), G_getLS(18,16), G_getW(lDescBg)-15, {anchorCcp=ccp(0, 0.5),lbType="left", fColor=ccc3(46, 52, 68)})
    -- 特权内容
    local leftIconBeginY = 175
    local maxAddNumLeft = acHstqdVoApi:getAcCfg("privilege1")
    local iconShow1 = self:getPriIcon(leftBg, ccp(iconX, leftIconBeginY), ccp(0, 1), 1, 1, iconW/100)
    local leftPri1 = G_addWrapLb(leftBg, ccp(lbX, iconShow1:getPositionY()-3), getlocal("ac_hstqd_lbPrivilege1", {originMaxStep+maxAddNumLeft}), G_getLS(20,18), lbWL, {anchorCcp=ccp(0, 1),lbType="left", childNum=1, fColor=ccc3(46, 52, 68)})
    -- 左侧解锁按钮
    if unloclFlagTb[1] == 0 then -- 没解锁
        G_addBtn(leftBg, self.layerNum, ccp(subBgWL/2, -10), getlocal("unlock_privilege"), "newUI_btn5.png", "newUI_btn5.png", btnTouch, {anchorCcp=ccp(0.5, 1), touchNum=4, tag=1})
    end

    -- 特权二
    local needValue2 = acHstqdVoApi:getAcCfg("opennum")[3]
    local rightBg = G_addSp(contentBg, ccp(bgW-10, subBgY), "ac_hstqd_bgR.png", {anchorCcp=ccp(1, 0), childNum=1})
    local subBgWR = G_getW(rightBg)
    local subBgHR = G_getH(rightBg)
    local lbWR = subBgWR - lbX - 10
    -- 解锁条件
    local rDescBg = G_addSp(rightBg, ccp(3, 183), "ac_hstqd_titleR.png", {anchorCcp=ccp(0, 0), childNum=1})
    local rDescLb = G_addWrapLb(rDescBg, ccp(15, G_getH(rDescBg)/2), getlocal("ac_hstqd_lbUnlockCondition", {math.min(needValue2, curChargeSch), needValue2}), G_getLS(18,16), G_getW(rDescBg)-15, {anchorCcp=ccp(0, 0.5),lbType="left", fColor=ccc3(112, 55, 55)})
    -- 特权内容
    local rightIconBeginY = 175
    local pri2Tb = acHstqdVoApi:getAcCfg("privilege2")
    local iconShow2 = self:getPriIcon(rightBg, ccp(iconX, rightIconBeginY), ccp(0, 1), 2, 1, iconW/100) -- 立即获得*个骰子
    local rightPri1 = G_addWrapLb(rightBg, ccp(lbX, iconShow2:getPositionY()-3), getlocal("ac_hstqd_lbPrivilege2", {pri2Tb[2]}), G_getLS(20,18), lbWR, {anchorCcp=ccp(0, 1),lbType="left", childNum=1, fColor=ccc3(161, 104, 58)})
    
    rightIconBeginY = rightIconBeginY - 53
    local iconShow3 = self:getPriIcon(rightBg, ccp(iconX, rightIconBeginY), ccp(0, 1), 2, 2, iconW/100) -- 最大步数增加
    local rightPri2 = G_addWrapLb(rightBg, ccp(lbX, iconShow3:getPositionY()-3), getlocal("ac_hstqd_lbPrivilege1", {originMaxStep+pri2Tb[1]}), G_getLS(20,18), lbWR, {anchorCcp=ccp(0, 1),lbType="left", childNum=1, fColor=ccc3(161, 104, 58)})

    rightIconBeginY = rightIconBeginY - 53
    local iconShow4 = self:getPriIcon(rightBg, ccp(iconX, rightIconBeginY), ccp(0, 1), 2, 3, iconW/100) -- 指定格子奖励升级
    local rightPri3 = G_addWrapLb(rightBg, ccp(lbX, iconShow4:getPositionY()-3), getlocal("ac_hstqd_lbPrivilege3"), G_getLS(20,18), lbWR, {anchorCcp=ccp(0, 1),lbType="left", childNum=1, fColor=ccc3(161, 104, 58)})
    -- 右侧解锁按钮
    if unloclFlagTb[2] == 0 then -- 没解锁
        G_addBtn(rightBg, self.layerNum, ccp(subBgWR/2, -10), getlocal("unlock_privilege"), "newUI_btn4.png", "newUI_btn4.png", btnTouch, {anchorCcp=ccp(0.5, 1), touchNum=4, tag=2})
    end
end

-- 获取特权图标
-- 一档特权(最大点数上增加数量)
-- privilege1=1,
-- 二档特权(最大点数上增加数量；增加骰子数)
function acHstqdPrivilegeSD:getPriIcon(parent, pos, anchor, priIndex, iconIndex, iconScale)
    -- 图标背景
    local iconBg = "iconBg_blue.png"
    local iconPic
    local stepAddNum
    local showMagnifier
    -- 加最大步数的
    if (priIndex == 1 and iconIndex == 1) or (priIndex == 2 and iconIndex == 2) then
        iconPic = "ac_hstqd_priIcon1.png"
        if priIndex == 1 and iconIndex == 1 then
            stepAddNum = acHstqdVoApi:getAcCfg("privilege1")
        elseif priIndex == 2 and iconIndex == 2 then
            stepAddNum = acHstqdVoApi:getAcCfg("privilege2")[1]
        end
    elseif priIndex == 2 and iconIndex == 1 then -- 立即获得多个骰子
        iconPic = "ac_hstqd_priIcon2.png"
    elseif priIndex == 2 and iconIndex == 3 then
        iconPic = "ac_hstqd_iconUp.png"
        showMagnifier = true
    end

    local iconW = 100*iconScale
    local function touchFunc()
        if showMagnifier == true then -- 展示奖励升级的弹板
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            acHstqdVoApi:showRewardUpSD(self.layerNum+1)
        end
    end
    local priIcon = G_addSp(parent, pos, iconPic, {anchorCcp=anchor, scale=iconScale, layerNum=self.layerNum, touchNum=3, callFun=touchFunc})
    local iconBg = G_addSp(priIcon, getCenterPoint(priIcon), iconBg, {anchorCcp=ccp(0.5, 0.5), childNum=-1})
    if stepAddNum then -- 增加最大步数的数字提示
        local numScale = 0.7
        -- 数字
        local numSp = G_addSp(priIcon, ccp(95, 85), "ac_hstqd_numAdd"..stepAddNum..".png", {anchorCcp=ccp(1, 0.5), scale=numScale})
        -- 加号
        G_addSp(priIcon, ccp(numSp:getPositionX()-G_getW(numSp)*numScale+5, numSp:getPositionY()), "ac_hstqd_add.png", {anchorCcp=ccp(1, 0.5), scale=0.3})
    end
    if showMagnifier == true then
        G_addSp(priIcon, ccp(100, 5), "ac_hstqd_magnifier.png", {anchorCcp=ccp(1, 0), scale=0.5})
    end
    return priIcon
end

function acHstqdPrivilegeSD:dispose()
    if self.showEffFlag ~= 0 then
        if self.confirmCallBack then
            self.confirmCallBack(self.showEffFlag)
        end
    end
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
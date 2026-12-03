-- 银龙部队 召唤boss需要的贡献度
acYlbdBossPointSD=newSmallDialog:new()

function acYlbdBossPointSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tvW = 540

	return nc
end

function acYlbdBossPointSD:disposeOther()

end

function acYlbdBossPointSD:initContent()
    -- 当前贡献度拥有数量
    self.bossCfg = acYlbdVoApi:getAcCfg("bossList")

    local vo = acYlbdVoApi:getAcVo()
    self.appear = 1
    if vo and vo.appear then
        self.appear = vo.appear
        self.acCfg = vo.acCfg
    end

    local pInfo = FormatItem(acYlbdVoApi:getAcCfg("pointProp"))[1] -- 贡献进道具
    local vo = acYlbdVoApi:getAcVo()
	local leftPNum = vo.p or 0 -- 剩余数量

    self.curBossLv = 1
    if vo and vo.bInfo then
        if vo.bInfo[3] > 0 then -- 没打死的
            self.curBossLv = vo.bInfo[1]
        else
            self.curBossLv = math.min(#self.bossCfg, vo.bInfo[1]+1)
        end
    end

    local pointLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-75), getlocal("ac_ylbd_lb_pointLeft", {pInfo.name, leftPNum}), G_getLS(20, 16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2})
    -- 横向晃动的tv
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 95), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, 170), {anchorCcp=ccp(0.5, 0), childNum=1})
    self:addTv()

    -- 确定按钮
    local function confirmFunc()
        if G_checkClickEnable()==false then
		    do
		        return
		    end
	    else
            base.setWaitTime=G_getCurDeviceMillTime()
	    end
    	PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 50), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5),childNum=1})
end

-- 横向滑动的奖励TV
function acYlbdBossPointSD:addTv(parent, rewards)
    local tvH = 170
    local proW = 102
    local cellW = #self.bossCfg*proW + 20

    local rewardTv
    local function eventHandler(handler, fn, index, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            local tmpSize = CCSizeMake(cellW, tvH)
            return tmpSize
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()

            local vo = acYlbdVoApi:getAcVo()
            local leftPNum = G_clone(vo.p) or 0 -- 剩余贡献点数量
            local bInfo = nil
            if vo and vo.bInfo then
                bInfo = vo.bInfo
            end
            -- 进度条
            local pointX = 5

            local killBossMaxLv = 0
            local proY = tvH/2

            for k, v in pairs(self.bossCfg) do

                local iconPic = "ac_ylbd_icon2.png"

                if k == self.curBossLv then
                elseif k < self.curBossLv then -- 已经击杀的
                    iconPic = "ac_ylbd_icon1.png"
                    killBossMaxLv = k
                    if self.appear > 1 then
                        iconPic = "ac_ylbd_icon1_v"..(self.appear)..".png"
                    end
                else
                    iconPic = "ac_ylbd_icon2.png"
                    if self.appear > 1 then
                        iconPic = "ac_ylbd_icon2_v"..(self.appear)..".png"
                    end
                end

                -- 击败状态图标
                local iconX = pointX + proW - 25
                G_addSp(cell,ccp(iconX, proY),iconPic,{anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.9})

                -- 等级
                local lvStr = G_LV()..k
                if k >= #self.bossCfg then
                    lvStr = G_LV()..getlocal("infoStation_mInfo_max")
                end
                G_addLb(cell, ccp(iconX, proY+53), lvStr, 20, {anchorCcp=ccp(0.5, 0.5), childNum=3})
                -- 需要点数
                G_addLb(cell, ccp(iconX, proY-53), FormatNumber(v.pointNeed), 20, {anchorCcp=ccp(0.5, 0.5), childNum=3})

                pointX = pointX + proW
            end
            -- 进度条
            local per
            if #self.bossCfg == self.curBossLv then
                per = 100
            else
                per = self:getPer(leftPNum, killBossMaxLv)
            end
            local proScaleX = #self.bossCfg
            AddProgramTimer(cell,ccp(cellW/2, proY),112,12,"","ac_ylbd_pointBarBg.png","ac_ylbd_pointBar.png",131,proScaleX,1,nil,18)
            local pointBar = cell:getChildByTag(112)
            pointBar=tolua.cast(pointBar,"CCProgressTimer")
            pointBar:setPercentage(per)
    

            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local function callback(...)
        return eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callback)
    rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(self.dialogWidth-20, tvH), nil)
    rewardTv:setPosition(ccp(10, 95))
    rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(rewardTv, 2)
    rewardTv:setMaxDisToBottomOrTop(50)

    local recordPoint=rewardTv:getRecordPoint()
    local recordX = -(proW*self.curBossLv)+self.dialogWidth/2
    if recordX > 0 then
        recordX = 0
    elseif recordX < -(proW*#self.bossCfg)+self.dialogWidth/2 then
        recordX = -(proW*#self.bossCfg)+self.dialogWidth/2
    end
    recordPoint.x = recordX
    rewardTv:recoverToRecordPoint(recordPoint)
end

function acYlbdBossPointSD:getPer(leftPoint, killBossMaxLv)
	local awardTbSize = #self.bossCfg
    local pW=100/awardTbSize
    local per = 0
    for i = 1, awardTbSize, 1 do
        if killBossMaxLv > 0 and i <= killBossMaxLv then
            per = per+pW
        elseif i >= (killBossMaxLv+1) then
            local addPer = math.min(leftPoint/self.bossCfg[i].pointNeed*pW, pW)
            per = per + addPer
            leftPoint = math.max(0, leftPoint - self.bossCfg[i].pointNeed) 
        end
    end
    return per
end

function acYlbdBossPointSD:tick()

end
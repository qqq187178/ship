-- 联合利剑 航母总属性展示
acLhljBoxHMAttSD=newSmallDialog:new()

function acLhljBoxHMAttSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLhljBoxHMAttSD:disposeOther()
    acLhljBoxVoApi:removeShowedDialog(self)

end

function acLhljBoxHMAttSD:initOtherParams(params)

end

function acLhljBoxHMAttSD:initContent()
    acLhljBoxVoApi:addShowedDialog(self)

    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    local function closePanel()
        self:close()
    end
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 1, layerNum=self.layerNum, anchorCcp = ccp(0.5, 0.5), opacity = 0, touchNum=3, callFun = closePanel})

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_hmAttBg.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5)})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 关闭按钮
    local closeFunc = function()
        self:close()
    end

    G_addSp(bg,ccp(bgW-62, bgH-45),"ac_lhlj_close3.png", {callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(0.5, 0.5)})

    -- 带兵量
    local lbY1 = bgH-108
    local tNum = acLhljBoxVoApi:getTroopsNum()
    local arrowSp = G_addSp(bg,ccp(297, lbY1),"ac_lhlj_arrow.png", {anchorCcp=ccp(0.5, 0.5)})
    
    local numLb1 = G_addLb(bg, ccp(arrowSp:getPositionX()+G_getW(arrowSp)/2-4, lbY1), getlocal("ac_lhlj_tNumLimit"), G_getLS(20, 18),{anchorCcp=ccp(0,0.5),childNum=1,fColor=G_ColorWhite})
    local numLb2 = G_addLb(bg, ccp(numLb1:getPositionX()+G_getW(numLb1)+15, lbY1), tNum, G_getLS(20, 18),{anchorCcp=ccp(0,0.5),childNum=1,fColor=ccc3(168, 255, 255)})
    local descLb = G_addWrapLb(bg, ccp(288, lbY1-G_getH(numLb2)/2-14), getlocal("ac_lhlj_tNumDesc"), G_getLS(18, 16), 260,{anchorCcp = ccp(0, 0.5),fColor=ccc3(175, 202, 216)})
    -- 属性信息汇总
    local attTitle = G_addWrapLb(bg, ccp(450, bgH-260), getlocal("ac_lhlj_hmAtt"), G_getLS(20, 18), 245,{anchorCcp = ccp(0.5, 0.5), childNum=1,fColor=ccc3(255, 255, 255), lbType="center"})
    self:addAttInfo()

end

function acLhljBoxHMAttSD:countAtt()
    local allAttTb = {} -- 基础属性
    local vo = acLhljBoxVoApi:getVo()
    -- 航母基础属性
    local eqHM = acLhljBoxVoApi:getEquipedHMData()
    local shipAtt = acLhljBoxVoApi:getShipDetailData(eqHM[1])[4]
    local hmPower = acLhljBoxVoApi:getTroopsCfgById(eqHM[1]).fight -- 航母战力

    local shipOtherAtt = eqHM[4][5]

    for k, v in pairs(shipAtt) do
        if allAttTb[v.key] == nil then
            allAttTb[v.key] = v.value
        else
            allAttTb[v.key] = allAttTb[v.key] + v.value
        end
    end

    for k, v in pairs(shipOtherAtt) do
        if allAttTb[v[1]] == nil then
            allAttTb[v[1]] = v[2]
        else
            allAttTb[v[1]] = allAttTb[v[1]] + v[2]
        end
    end
    --配件列表
    local accessoryAtt = {}
    local accessoryCfg = acLhljBoxCfg.accessoryCfg
    local aNum = SizeOfTable(accessoryCfg)
    for i = 1, aNum, 1 do
        local sData = vo.used["e" ..i]
        if sData then
            local accAtt = acLhljBoxVoApi:getAccessoryAttr(sData[4])
            local accPower = acLhljBoxVoApi:getEquipedAccPower(accAtt)
            for k, v in pairs(accAtt) do
                -- if allAttTb[v.key] == nil then
                --     allAttTb[v.key] = v.value
                -- else
                --     allAttTb[v.key] = allAttTb[v.key] + v.value
                -- end

                if accessoryAtt[v.key] == nil then
                    accessoryAtt[v.key] = v.value
                else
                    accessoryAtt[v.key] = accessoryAtt[v.key] + v.value
                end

            end

            hmPower = hmPower + accPower
        end
    end

    return allAttTb, hmPower, accessoryAtt
end

function acLhljBoxHMAttSD:addAttInfo()
    -- local hmAttSort={"speed","life","attack","defence","accurate","avoid","critical","decritical","pierce","block","critDmg","decritDmg"}
    local hmAttSort = acLhljBoxVoApi:getCfg().sort
    local allAttTb, hmPower, accessoryAtt = self:countAtt()
    local titleX = 350
    local attValueX = titleX + G_getLS(150, 160)
    local lbBeginY = self.bgH - 308

    -- 航母战力
    local powerDesc = G_addWrapLb(self.panelBg,ccp(titleX, lbBeginY),getlocal("city_info_power"),G_getLS(16,14),G_getLS(90, 120), {fColor = ccc3(255,255,255),anchorCcp=ccp(0,0.5), lbType="left"})
    local powerValue = G_addWrapLb(self.panelBg,ccp(attValueX, lbBeginY),hmPower,G_getLS(16,14), 60, {fColor = ccc3(255,255,255),anchorCcp=ccp(1,0.5), lbType="right"})
    lbBeginY = lbBeginY - 33
    -- 其他属性
    for k, v in pairs(hmAttSort) do
        local key = v

        local baseAttValue = allAttTb[key] or 0
        local addValue = accessoryAtt[key] or 0

        if baseAttValue > 0 or addValue > 0 then
            local title = G_addWrapLb(self.panelBg,ccp(titleX, lbBeginY),getlocal(string.format("crazytank_property_%s", key), {""}),G_getLS(16,14), G_getLS(90, 120), {fColor = ccc3(255,255,255),anchorCcp=ccp(0,0.5), lbType="left"})
            local desc = G_addWrapLb(self.panelBg,ccp(attValueX, lbBeginY),acLhljBoxVoApi:formatAttributeValue(key, baseAttValue),G_getLS(16,14), 60, {fColor = ccc3(255,255,255),anchorCcp=ccp(1,0.5), lbType="right"})
            -- 配将附加属性
            local addValue = accessoryAtt[key] or 0
            if addValue > 0 then
                G_addWrapLb(self.panelBg,ccp(desc:getPositionX()+5, lbBeginY),"+"..acLhljBoxVoApi:formatAttributeValue(key, addValue),G_getLS(16,14), 60, {anchorCcp=ccp(0,0.5), lbType="left", fColor=ccc3(122, 250, 255)})
            end
    
            G_addSp(self.panelBg,ccp(465, lbBeginY-17),"ac_lhlj_line.png", {anchorCcp=ccp(0.5, 0.5)})
            lbBeginY = lbBeginY - 33
        end

    end
end

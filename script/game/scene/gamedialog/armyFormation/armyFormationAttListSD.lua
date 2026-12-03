-- 军阵 技能库（阵势随机属性预览弹板）
armyFormationAttListSD=newSmallDialog:new()

function armyFormationAttListSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function armyFormationAttListSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.groupInfo = armyFormationVoApi:getConfig("attrShowList")
    self.groupCount = SizeOfTable(self.groupInfo)

    local tvY = 20
    local tvBgH = self.bgSize.height - tvY - 50
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, 20), "newUI_bkg.png", CCRect(25, 25, 1, 1), CCSizeMake(self.bgSize.width - 10, tvBgH), {anchorCcp=ccp(0.5, 0), childNum=1})

    self.tvW=G_getW(tvBg)
    self.tvH=tvBgH - 10
    local cellH = self:getTotalCellH()

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(tvBg, ccp(0, 5), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, 1, {childNum=2})

end

function armyFormationAttListSD:tvHandler(cell,idx,cellH)
    local beginY = cellH
    for i = 1, self.groupCount, 1 do
        local bgH = self:getEachCellH(i)

        local attBg = G_addScale9Sp(cell, ccp(self.tvW/2, beginY), "newUI_bkg3.png", CCRect(14, 14, 1, 1), CCSizeMake(self.tvW - 10, bgH), {anchorCcp=ccp(0.5, 1), childNum=1})
        -- 标题
        local titleBg = G_addSp(attBg, ccp(0, G_getH(attBg) - 5), "newUI_titleBkg2.png", {anchorCcp=ccp(0, 1),childNum=1})
        local titleLb = G_addWrapLb(titleBg, getCenterPoint(titleBg), getlocal("armyFormation_lb_attPoolTitle", {i}), G_getLS(20,18), G_getW(titleBg) - 10, {anchorCcp=ccp(0.5,0.5),lbType="center",childNum=1})

        local attArr = self.groupInfo[i]
        for k, v in pairs(attArr) do
            local descTb = armyFormationVoApi:formatAttPreviewDesc(i, k)
            local attName = descTb.attName
            local minValueStr = descTb.minValueStr
            local maxValueStr = descTb.maxValueStr

            local lbY = titleBg:getPositionY() - G_getH(titleBg) - 30 - (k-1) * 30
            local nameLbX = 20
            local valueLbX = G_getW(attBg)/2 + G_getLS(40, 110)
            local attNameLb = G_addLb(attBg, ccp(nameLbX, lbY), attName, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            local attValueLb = G_addLb(attBg, ccp(valueLbX, lbY), minValueStr.." ~ "..maxValueStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        end

        beginY = beginY - bgH - 5
    end

end

-- cell总高度
function armyFormationAttListSD:getTotalCellH()
    local totalH = 0
    for i = 1, self.groupCount, 1 do
        totalH = totalH + self:getEachCellH(i) + 5
    end
    return totalH
end

-- 每个分组需要的高度
function armyFormationAttListSD:getEachCellH(groupIndex)
    local totalH_eachGroup = 0
    local attLbH = 30
    local singleGroupInfo = self.groupInfo[groupIndex]
    local attH = #singleGroupInfo * attLbH
    totalH_eachGroup = attH + 65
    return totalH_eachGroup
end
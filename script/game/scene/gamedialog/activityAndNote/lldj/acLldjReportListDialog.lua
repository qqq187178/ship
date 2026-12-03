--[[
	--战报列表	
]]

acLldjReportListDialog = commonDialog:new()
function acLldjReportListDialog:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acLldjReportListDialog:initTableView()
    self:initUI()
end


function acLldjReportListDialog:ctor(layerNum)
end

function acLldjReportListDialog:dispose()

end


function acLldjReportListDialog:initUI()
    self.panelLineBg:setVisible(false)

    self.reportList = acLldjVoApi:getVo():getReportList()

    --页面自定义UI放在 self.panel 上
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end

    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0.5, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition( self.bgSize.width * 0.5, 0 )
    self.bgLayer:addChild(self.panel)

    --创建列表
    local tvWidth = self.bgSize.width
    local tvHeight = self.bgSize.height - 80 - 20
    local tvSize = CCSizeMake(tvWidth, tvHeight)
    local cellSize = CCSizeMake( tvWidth, 125) 
    self.tv = G_createTableView(tvSize, handler(self, self.getCellNum), 
    					cellSize, handler(self,self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 10)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.panel:addChild(self.tv)    
end

function acLldjReportListDialog:getCellNum()
	local list = acLldjVoApi:getVo():getReportList()
	return #list
end

function acLldjReportListDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
    local index = idx + 1
    local info = self.reportList[index] or {}
    local reportVo = acLldjVoApi:getReportVo(info.id)

    local itemBgPic, ccrect, readIconBgPic = "newLetterBgNoRead.png", CCRect(5, 23, 1, 1), "newLetterIconNoRead.png"
    if reportVo.isRead == true then
        itemBgPic, ccrect, readIconBgPic = "newLetterBgRead.png", CCRect(5, 5, 1, 1), "newLetterIconRead.png"
    end

	local bg = G_addSp(cell, ccp( cSize.width * 0.5, cSize.height * 0.5),
					 itemBgPic, {anchorCcp=ccp(0.5, 0.5), layerNum = self.layerNum, callFun = function()

					        if not G_checkClickEnable() then
					            do return end
					        else
					            base.setWaitTime = G_getCurDeviceMillTime()
					        end
					        PlayEffect(audioCfg.mouseClick)

					        acLldjVoApi:openReportDialog(info.id, self.layerNum + 1)
					 end} )
	local emailIconBg = G_addSp(bg, ccp(0, G_getH(bg) * 0.5), readIconBgPic ,{anchorCcp=ccp(0,0.5)} )

	--名字
	local posX = G_getPx(emailIconBg) + G_getW(emailIconBg) + 10
	local posY = G_getH(bg) - 30
    local nameLb= G_addWrapLb(bg, ccp(posX, G_getH(bg)*0.5), getlocal("arena_rank_challenge", {reportVo.enemyName}), G_getLS(22, 18), 360, 
            {bold = true, lbType = "left", fColor = G_ColorYellow, anchorCcp = ccp(0, 0.5)} )	

    local timeStr = G_getDataTimeStr(reportVo.time or 0 )
	G_addWrapLb(bg, ccp(posX, posY), timeStr, G_getLS(22, 18), 200, 
            {lbType = "left", anchorCcp = ccp(0, 0.5), fColor = G_ColorGreen})

    local fColor=G_ColorGreen
    local descStr=""
    if tonumber(reportVo.score)>0 then
        fColor=G_ColorEquipGreen
        descStr=getlocal("lldj_fight_report_desc", {"+"..reportVo.score})
    else
        fColor=G_ColorRed
        descStr=getlocal("lldj_fight_report_desc", {reportVo.score})
    end
    G_addWrapLb(bg, ccp(posX, 30), descStr, G_getLS(22, 18), 520, {lbType = "left", fColor = fColor, anchorCcp = ccp(0, 0.5)} )   

    local resultPic = (reportVo.isVictory == 1) and "SuccessHeader.png" or "LoseHeader.png"
    local resultSp = G_addSp(bg, ccp(G_getW(bg), G_getH(bg) * 0.5 + 5), resultPic, {anchorCcp = ccp(1, 0.5), scale = 0.3})
    
end

function acLldjReportListDialog:tick()
    local flag = acLldjVoApi:getFlag()
    if flag == 0 then
        self:refresh()
        acLldjVoApi:setFlag(1)
    end
end

function acLldjReportListDialog:refresh()
    if self~=nil then
        local reportNum = self:getCellNum()
        if reportNum <= 0 then
            self:close()
            do return end
        end
        if self.tv~=nil then
            self.tv:reloadData()
        end
    end
end

return acLldjReportListDialog
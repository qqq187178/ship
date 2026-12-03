
-- 组件拓展 共震效果
zjtzGzSD=newSmallDialog:new()

function zjtzGzSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function zjtzGzSD:dispose()

end

function zjtzGzSD:initOtherParams(params)
end

function zjtzGzSD:initContent()
    self.addTableViewForbidSp = true -- 增加屏蔽层
    local xx,xx2,getIdxTb = zjtzVoApi:getQd_gz()
    self.getIdxTb = getIdxTb
    self.dataList = {}
    self.tvH = 0
    for k,v in pairs(componentUpCfg.Amplifierskill) do
        self.dataList[k] = {
                {titleStr = getlocal("zjtz_gz"..k)}
            }
        self.tvH = self.tvH + 40

        for k2,v2 in pairs(v) do
            local sxNameTb = {}
            local sxNumTb = {}
            for k3,v3 in pairs(v2.attribute) do
                table.insert(sxNameTb, getlocal("property_"..k3))
                table.insert(sxNumTb, redEquipVoApi:getEffectValueStr(k3, v3))
            end
            if SizeOfTable(v2.color)<=2 then
                self.tvH = self.tvH + 80
            else
                self.tvH = self.tvH + 160
            end
            table.insert(self.dataList[k], {v2, sxNameTb, sxNumTb})
        end
    end

    self:initLayer(self.contentBg)
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function zjtzGzSD:initLayer(layer)
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, self.tvH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local sy = self.tvH
            for k,v in pairs(self.dataList) do
                local titleSp = G_addSp(cell, ccp(10, sy), "zjtz_panel_title_bkg.png", {anchorCcp=ccp(0,1)})
                G_addLb(titleSp, ccp(20,G_getH(titleSp)*0.5), v[1].titleStr, 20, {anchorCcp=ccp(0,0.5)})
                sy = sy - 40
                for k2,v2 in pairs(v) do
                    if k2>1 then
                        local cfg = v2[1]
                        local cellSp = G_addScale9Sp(cell, ccp(10, sy), "newUI_bkg6.png", CCRect(13,13,2,2), CCSizeMake(self.conW-20, SizeOfTable(cfg.color)<=2 and 80 or 160), {anchorCcp=ccp(0,1)})
                        local lineSp = G_addSp(cellSp, ccp(0, 0), "zjtz_line.png", {anchorCcp=ccp(0,0)})
                        lineSp:setScaleX(G_getW(cellSp)/G_getW(lineSp))

                        local fColor = self.getIdxTb[k]==(k2-1) and G_ColorGreenNew or G_ColorGray

                        if SizeOfTable(v2[2])==1 then
                            local str = v2[2][1]..v2[3][1]
                            G_addLb(cellSp, ccp(G_getW(cellSp)-20, G_getH(cellSp)*0.5), str, G_getLS(20,18), {anchorCcp=ccp(1,0.5), childNum=2,fColor=fColor})
                        else
                            G_addLb(cellSp, ccp(G_getW(cellSp)-20, G_getH(cellSp)*0.5+15),v2[2][1]..v2[3][1],G_getLS(20,18), {anchorCcp=ccp(1,0.5), childNum=2,fColor=fColor})
                            G_addLb(cellSp, ccp(G_getW(cellSp)-20, G_getH(cellSp)*0.5-15),v2[2][2]..v2[3][2],G_getLS(20,18), {anchorCcp=ccp(1,0.5), childNum=2,fColor=fColor})
                        end

                        local kidx = 1
                        for k3,v3 in pairs(cfg.color) do
                            local itemBkg = G_addSp(cellSp, ccp(kidx%2==1 and 20 or 150, SizeOfTable(cfg.color)<=2 and 40 or (kidx<=2 and 40 or 120)), "zjtz_xp_bkg1.png", {anchorCcp=ccp(0,0.5), scale=0.6})
                            G_addSp(itemBkg, G_getC(itemBkg), tacticalVoApi:getZfqPic(string.sub(k3,5)), {anchorCcp=ccp(0.5,0.5)})
                            local hasNum = zjtzVoApi:getBsNumByColorIdx(k3)
                            G_addLb(cellSp, ccp(G_getPx(itemBkg)+68, G_getPy(itemBkg)), hasNum.."/"..v3, 22, {anchorCcp=ccp(0,0.5)})
                            kidx = kidx + 1
                        end
                        sy = sy - G_getH(cellSp)
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end



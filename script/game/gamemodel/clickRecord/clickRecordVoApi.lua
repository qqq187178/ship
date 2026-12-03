clickRecordVoApi={
	allClickRecordVo={},
	maxNum=20,
    require "luascript/script/game/gamemodel/clickRecord/clickRecordVo",
}
function clickRecordVoApi:clearBookmark()
    for k,v in pairs(self.allClickRecordVo) do
         v=nil
    end
    self.allClickRecordVo=nil
    self.allClickRecordVo={}
end
function clickRecordVoApi:updateAll(data)
	self.allClickRecordVo={}
	if data then
		for k,v in pairs(data) do
		    local bvo = clickRecordVo:new()
		    bvo:initWithData(v.id,v.type,v.name,v.x,v.y)
	        table.insert(self.allClickRecordVo,bvo)
		end
	end
end

function clickRecordVoApi:getAllBookmark()
	return self.allClickRecordVo
end

function clickRecordVoApi:getBookmarkByType(type)
	local bookmarks={}
	local allBookmark=self:getAllBookmark()
	if type==nil or type==0 then
		bookmarks=allBookmark
	else
		for k,v in pairs(allBookmark) do
			if v.type then
				for m,n in pairs(v.type) do
					if n==type then
						table.insert(bookmarks,v)
					end
				end
			end
		end
	end
	return bookmarks
end

function clickRecordVoApi:getBookmarkNum(type)
	local bookmarks=self:getBookmarkByType(type)
	local num=SizeOfTable(bookmarks)
	return num
end

function clickRecordVoApi:isBookmark(x,y,type)
	local hasBookmark=false
	local allBookmark=self:getAllBookmark()
	for k,v in pairs(allBookmark) do
		if tostring(v.x)==tostring(x) and tostring(v.y)==tostring(y) then
			hasBookmark=true
			if type then
				hasBookmark=false
				--for m,n in pairs(v.type) do
					if v.type==type then
						hasBookmark=true
					end
				--end
			end
		end
	end
	return hasBookmark
end

function clickRecordVoApi:addClickRecord(landData)
	if landData.type==6 and landData.oid==playerVoApi:getUid() then
		return false
	end
	local userName = getlocal("world_island_"..landData.type)
	local userInfo = userName.."(lv."..landData.level..")"
	self:addBookmark(landData.id,landData.type,userInfo,landData.x,landData.y)
end

function clickRecordVoApi:addBookmark(id,type,name,x,y)
	if self:isBookmark(x,y) then
		-- 如果坐标点已经存在，删除之后再添加
	    self:deleteBookmark(x,y)
	end
    local bvo = clickRecordVo:new()
    bvo:initWithData(id,type,name,x,y)
    -- 如果已满，则删除第一个数据
    if table.getn(self.allClickRecordVo)>(self.maxNum-1) then
        table.remove(self.allClickRecordVo,1)
    end
    table.insert(self.allClickRecordVo,bvo)
	return true
end

function clickRecordVoApi:changeType(x,y,type)
	local hasType=false
	local allBookmark=self:getAllBookmark()
	local key
	for k,v in pairs(self:getAllBookmark()) do
		if tostring(v.x)==tostring(x) and tostring(v.y)==tostring(y) then
			key=k  
            if self.allClickRecordVo[k].type[type]==0 then
                self.allClickRecordVo[k].type[type]=type
            else
                self.allClickRecordVo[k].type[type]=0
            end

		end
	end

end

function clickRecordVoApi:deleteBookmark(x,y)
	local allBookmark=self:getAllBookmark()
	for k,v in pairs(allBookmark) do
		if tostring(v.x)==tostring(x) and tostring(v.y)==tostring(y) then
			table.remove(self.allClickRecordVo,k)
		end
	end
end

function clickRecordVoApi:getMaxNum()
	return self.maxNum
end


function clickRecordVoApi:changeText(x,y,str)
	local allBookmark=self:getAllBookmark()
	for k,v in pairs(allBookmark) do
		if tostring(v.x)==tostring(x) and tostring(v.y)==tostring(y) then
			self.allClickRecordVo[k].name=str
		end
	end
end
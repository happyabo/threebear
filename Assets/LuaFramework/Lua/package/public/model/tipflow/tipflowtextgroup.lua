local stringutil = require('util.string_util')

return function(_go, _Desc, _Score)
	local tipflowtextgroup = {}
	tipflowtextgroup.bFlowing = false
	tipflowtextgroup.Desc = _Desc
	tipflowtextgroup.Score = _Score
	tipflowtextgroup.gameObject = _go

	function tipflowtextgroup:Init( str )
		self.Desc = _Desc
		self.Score = _Score
		local index1,index2 = string.find(str, "|#_&113|")
		if index1 ~= nil and index1 > 0 then
			local arr = string.split(str, "|#_&113|")
	        self.Desc.text = arr[1]
	        self.Score.text = arr[2]
	    else
	        self.Desc.text = str
	        self.Score.text = ""
	    end

		self.bFlowing = true
	end
	return tipflowtextgroup
end